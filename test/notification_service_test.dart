import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:zikirmatik/hicri_takvim.dart';
import 'package:zikirmatik/notification_service.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/storage_service.dart';

void main() {
  late tz.Location oncekiKonum;

  setUpAll(() {
    tz_data.initializeTimeZones();
    oncekiKonum = tz.local;
  });

  setUp(() async {
    StorageService.debugReset();
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
  });

  tearDown(() {
    StorageService.debugReset();
    PrayerService.debugResetCaches();
    tz.setLocalLocation(oncekiKonum);
  });

  test('Bugün sessize alınan vakit silinmek yerine yarına planlanır', () {
    final istanbul = tz.getLocation('Europe/Istanbul');
    tz.setLocalLocation(istanbul);

    final simdi = tz.TZDateTime(istanbul, 2026, 11, 13, 10, 0);
    final vakitler = <String, dynamic>{
      'Fajr': '06:00',
      'Sunrise': '07:30',
      'Dhuhr': '13:00 (+03)',
      'Asr': '15:30',
      'Maghrib': '18:00',
      'Isha': '19:30',
    };

    final planlar = NotificationService.vakitPlanlariniHesapla(
      vakitler,
      konum: istanbul,
      konumSimdi: simdi,
      simdi: simdi,
      bugunSessiz: const {2},
    );

    final ogle = planlar.singleWhere((p) => p.index == 2);
    final ikindi = planlar.singleWhere((p) => p.index == 3);

    expect(ogle.zaman, tz.TZDateTime(istanbul, 2026, 11, 14, 13, 0));
    expect(ikindi.zaman, tz.TZDateTime(istanbul, 2026, 11, 13, 15, 30));
  });

  test('Yurt dışı şehirde Cuma bildirimi çift saat dilimi dönüşümü yapmaz', () {
    final istanbul = tz.getLocation('Europe/Istanbul');
    final newYork = tz.getLocation('America/New_York');
    tz.setLocalLocation(istanbul);

    final konumSimdi = tz.TZDateTime(newYork, 2026, 11, 13, 9, 0);
    final simdi = tz.TZDateTime.from(konumSimdi, istanbul);

    final cumaZamani = NotificationService.cumaBildirimZamaniHesapla(
      konum: newYork,
      konumSimdi: konumSimdi,
      simdi: simdi,
      kaynakSaat: 12,
      kaynakDakika: 0,
    );

    expect(cumaZamani, isNotNull);
    expect(cumaZamani!.year, 2026);
    expect(cumaZamani.month, 11);
    expect(cumaZamani.day, 13);
    expect(cumaZamani.hour, 20);
    expect(cumaZamani.minute, 0);
  });

  test('Cuma günü öğle ile çakışmada öğle ertesi güne kayar ve ID uyumu korunur',
      () async {
    final istanbul = tz.getLocation('Europe/Istanbul');
    tz.setLocalLocation(istanbul);

    await StorageService.saveCumaBildirimi(true);
    await StorageService.saveVakitHatirlatmaDakika(10);

    final simdi = tz.TZDateTime(istanbul, 2026, 11, 13, 10, 0);
    final vakitler = <String, dynamic>{
      'Fajr': '06:00',
      'Sunrise': '07:30',
      'Dhuhr': '13:00',
      'Asr': '15:30',
      'Maghrib': '18:00',
      'Isha': '19:30',
    };

    final plan = NotificationService.bildirimPlaniniHesapla(
      vakitler,
      konum: istanbul,
      konumSimdi: simdi,
      simdi: simdi,
    );

    final ogle = plan.vakitPlanlari.singleWhere((p) => p.index == 2);
    expect(plan.cumaZamani, tz.TZDateTime(istanbul, 2026, 11, 13, 13, 0));
    expect(ogle.zaman, tz.TZDateTime(istanbul, 2026, 11, 14, 13, 0));
    expect(plan.hatirlatmaZamanlari[2],
        tz.TZDateTime(istanbul, 2026, 11, 13, 12, 50));
    expect(plan.beklenenIdler, containsAll(<int>[2, 22, 60]));
  });

  test('Cuma günü öğle sessize alınırsa Cuma bildirimi de sonraki haftaya kayar',
      () async {
    final istanbul = tz.getLocation('Europe/Istanbul');
    tz.setLocalLocation(istanbul);
    await StorageService.saveCumaBildirimi(true);

    final simdi = tz.TZDateTime(istanbul, 2026, 11, 13, 10, 0);
    final vakitler = <String, dynamic>{
      'Fajr': '06:00',
      'Sunrise': '07:30',
      'Dhuhr': '13:00',
      'Asr': '15:30',
      'Maghrib': '18:00',
      'Isha': '19:30',
    };

    final plan = NotificationService.bildirimPlaniniHesapla(
      vakitler,
      konum: istanbul,
      konumSimdi: simdi,
      simdi: simdi,
      bugunSessiz: const {2},
    );

    final ogle = plan.vakitPlanlari.singleWhere((p) => p.index == 2);
    expect(ogle.zaman, tz.TZDateTime(istanbul, 2026, 11, 14, 13, 0));
    expect(plan.cumaZamani, tz.TZDateTime(istanbul, 2026, 11, 20, 13, 0));
    expect(plan.tekSeferlikIdler, contains(60));
  });

  test(
      'Bugün sessize alınan normal vakitler ve haftalık öğle tekSeferlikIdler içinde işaretlenir',
      () async {
    final istanbul = tz.getLocation('Europe/Istanbul');
    tz.setLocalLocation(istanbul);
    await StorageService.saveCumaBildirimi(true);
    await StorageService.saveVakitHatirlatmaDakika(10);

    final pazartesi = tz.TZDateTime(istanbul, 2026, 11, 9, 10, 0);
    final vakitler = <String, dynamic>{
      'Fajr': '06:00',
      'Sunrise': '07:30',
      'Dhuhr': '13:00',
      'Asr': '15:30',
      'Maghrib': '18:00',
      'Isha': '19:30',
    };

    final plan = NotificationService.bildirimPlaniniHesapla(
      vakitler,
      konum: istanbul,
      konumSimdi: pazartesi,
      simdi: pazartesi,
      bugunSessiz: const {2, 3},
    );

    expect(plan.tekSeferlikIdler, containsAll(<int>[3, 22, 23, 71]));
    expect(plan.tekSeferlikIdler.contains(60), isFalse);
    expect(plan.tekSeferlikIdler.contains(2), isFalse);
    expect(plan.tekSeferlikIdler.contains(4), isFalse);
    expect(
      plan.ogleHaftalikPlanlar[71],
      tz.TZDateTime(istanbul, 2026, 11, 16, 13, 0),
    );

    await StorageService.saveCumaBildirimi(false);
    final cumaKapaliPlan = NotificationService.bildirimPlaniniHesapla(
      vakitler,
      konum: istanbul,
      konumSimdi: pazartesi,
      simdi: pazartesi,
      bugunSessiz: const {2},
    );

    expect(cumaKapaliPlan.tekSeferlikIdler, containsAll(<int>[2, 22]));
    expect(cumaKapaliPlan.tekSeferlikIdler.contains(60), isFalse);
  });

  test('Sessiz saatler Cuma, sahur, günün duası ve hatırlatmalara uygulanır',
      () async {
    final istanbul = tz.getLocation('Europe/Istanbul');
    tz.setLocalLocation(istanbul);

    await StorageService.saveSessizSaatler(true);
    await StorageService.saveSessizAraligi(23 * 60, 6 * 60);
    await StorageService.saveSahurAlarmi(true);
    await StorageService.saveCumaBildirimi(true);
    await StorageService.saveVakitHatirlatmaDakika(15);

    final simdi = tz.TZDateTime(istanbul, 2026, 2, 20, 4, 0);
    expect(hicriTariheCevir(DateTime(2026, 2, 20)).ay, 9);
    final vakitler = <String, dynamic>{
      'Fajr': '06:10',
      'Sunrise': '07:30',
      'Dhuhr': '13:00',
      'Asr': '15:30',
      'Maghrib': '18:00',
      'Isha': '19:30',
    };

    final plan = NotificationService.bildirimPlaniniHesapla(
      vakitler,
      konum: istanbul,
      konumSimdi: simdi,
      simdi: simdi,
    );

    expect(plan.sahurZamani, isNull);
    expect(plan.hatirlatmaZamanlari.containsKey(0), isFalse);
    expect(plan.beklenenIdler.contains(40), isFalse);
    expect(plan.beklenenIdler.contains(20), isFalse);
    expect(plan.beklenenIdler.contains(0), isTrue);

    await StorageService.saveSessizAraligi(12 * 60, 14 * 60);
    final planOgleSessiz = NotificationService.bildirimPlaniniHesapla(
      vakitler,
      konum: istanbul,
      konumSimdi: simdi,
      simdi: simdi,
    );

    expect(planOgleSessiz.cumaZamani, isNull);
    expect(planOgleSessiz.beklenenIdler.contains(60), isFalse);
    expect(planOgleSessiz.beklenenIdler.contains(2), isFalse);
    expect(planOgleSessiz.sahurZamani,
        tz.TZDateTime(istanbul, 2026, 2, 20, 5, 40));
    expect(planOgleSessiz.beklenenIdler, contains(40));
  });

  test('Sahur alarmı Ramazan ayı dışında planlanmaz', () async {
    final istanbul = tz.getLocation('Europe/Istanbul');
    tz.setLocalLocation(istanbul);

    await StorageService.saveSahurAlarmi(true);

    final simdi = tz.TZDateTime(istanbul, 2026, 11, 13, 4, 0);
    expect(hicriTariheCevir(DateTime(2026, 11, 13)).ay, isNot(9));
    final vakitler = <String, dynamic>{
      'Fajr': '06:10',
      'Sunrise': '07:30',
      'Dhuhr': '13:00',
      'Asr': '15:30',
      'Maghrib': '18:00',
      'Isha': '19:30',
    };

    final plan = NotificationService.bildirimPlaniniHesapla(
      vakitler,
      konum: istanbul,
      konumSimdi: simdi,
      simdi: simdi,
    );

    expect(plan.sahurZamani, isNull);
    expect(plan.beklenenIdler.contains(40), isFalse);
  });

  test(
      'Haftalık öğle planları şehir saat diliminde Cumayı atlar ve beklenen IDleri içerir',
      () async {
    final istanbul = tz.getLocation('Europe/Istanbul');
    final newYork = tz.getLocation('America/New_York');
    tz.setLocalLocation(istanbul);

    await StorageService.saveCumaBildirimi(true);

    final konumSimdi = tz.TZDateTime(newYork, 2026, 11, 13, 9, 0);
    final simdi = tz.TZDateTime.from(konumSimdi, istanbul);
    final vakitler = <String, dynamic>{
      'Fajr': '05:30',
      'Sunrise': '06:45',
      'Dhuhr': '12:00',
      'Asr': '14:30',
      'Maghrib': '16:45',
      'Isha': '18:00',
      '_timezone': 'America/New_York',
    };

    final plan = NotificationService.bildirimPlaniniHesapla(
      vakitler,
      konum: newYork,
      konumSimdi: konumSimdi,
      simdi: simdi,
    );

    expect(plan.ogleHaftalikPlanlar.length, 6);
    expect(
      plan.ogleHaftalikPlanlar.keys.toSet(),
      <int>{2, 71, 72, 73, 74, 77},
    );
    expect(plan.ogleHaftalikPlanlar.containsKey(75), isFalse);
    for (final zaman in plan.ogleHaftalikPlanlar.values) {
      final kaynak = tz.TZDateTime.from(zaman, newYork);
      expect(kaynak.weekday, isNot(DateTime.friday));
      expect(kaynak.hour, 12);
      expect(kaynak.minute, 0);
    }
    expect(
      plan.beklenenIdler,
      containsAll(<int>[2, 60, 71, 72, 73, 74, 77]),
    );
    expect(plan.beklenenIdler.contains(75), isFalse);

    final honolulu = tz.getLocation('Pacific/Honolulu');
    final honoluluSimdi = tz.TZDateTime(honolulu, 2026, 11, 13, 9, 0);
    final istanbulSimdi = tz.TZDateTime.from(honoluluSimdi, istanbul);
    final honoluluVakitler = <String, dynamic>{
      'Fajr': '05:30',
      'Sunrise': '06:45',
      'Dhuhr': '12:30',
      'Asr': '15:00',
      'Maghrib': '17:45',
      'Isha': '19:00',
      '_timezone': 'Pacific/Honolulu',
    };

    final honoluluPlan = NotificationService.bildirimPlaniniHesapla(
      honoluluVakitler,
      konum: honolulu,
      konumSimdi: honoluluSimdi,
      simdi: istanbulSimdi,
    );

    expect(honoluluPlan.ogleHaftalikPlanlar.length, 6);
    expect(
      honoluluPlan.ogleHaftalikPlanlar.keys.toSet(),
      <int>{2, 71, 72, 73, 74, 77},
    );
    expect(honoluluPlan.ogleHaftalikPlanlar.containsKey(75), isFalse);
    expect(honoluluPlan.ogleHaftalikPlanlar.containsKey(76), isFalse);
    for (final zaman in honoluluPlan.ogleHaftalikPlanlar.values) {
      final kaynak = tz.TZDateTime.from(zaman, honolulu);
      expect(kaynak.weekday, isNot(DateTime.friday));
      expect(kaynak.hour, 12);
      expect(kaynak.minute, 30);
    }
    expect(
      honoluluPlan.beklenenIdler,
      containsAll(<int>[2, 60, 71, 72, 73, 74, 77]),
    );
    expect(honoluluPlan.beklenenIdler.contains(75), isFalse);
    expect(honoluluPlan.beklenenIdler.contains(76), isFalse);
  });

  test('planlamaModu Android platform eklentisi yoksa fail-closed inexact döner',
      () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final mod = await NotificationService.planlamaModu();
    expect(mod, AndroidScheduleMode.inexactAllowWhileIdle);
  });

  test('bildirimImzasi exact ve inexact planlama kiplerini ayırt eder', () {
    final istanbul = tz.getLocation('Europe/Istanbul');
    tz.setLocalLocation(istanbul);

    final gun = tz.TZDateTime(istanbul, 2026, 11, 13, 10, 0);
    final vakitler = <String, dynamic>{
      'Fajr': '06:00',
      'Sunrise': '07:30',
      'Dhuhr': '13:00',
      'Asr': '15:30',
      'Maghrib': '18:00',
      'Isha': '19:30',
      '_timezone': 'Europe/Istanbul',
    };

    final inexactImza = NotificationService.bildirimImzasi(
      vakitler,
      gun,
      planlamaModu: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    final exactImza = NotificationService.bildirimImzasi(
      vakitler,
      gun,
      planlamaModu: AndroidScheduleMode.exactAllowWhileIdle,
    );

    expect(inexactImza, isNot(equals(exactImza)));
    expect(inexactImza.endsWith('|inexact'), isTrue);
    expect(exactImza.endsWith('|exact'), isTrue);
  });

  test('bildirimImzasi Ramazan sahur aktif ve pasif durumlarını ayırt eder',
      () async {
    final istanbul = tz.getLocation('Europe/Istanbul');
    tz.setLocalLocation(istanbul);
    await StorageService.saveSahurAlarmi(true);

    final gun = tz.TZDateTime(istanbul, 2026, 2, 20, 10, 0);
    final vakitler = <String, dynamic>{
      'Fajr': '06:10',
      'Sunrise': '07:30',
      'Dhuhr': '13:00',
      'Asr': '15:30',
      'Maghrib': '18:00',
      'Isha': '19:30',
      '_timezone': 'Europe/Istanbul',
    };

    final ramazanImza = NotificationService.bildirimImzasi(
      vakitler,
      gun,
      planlamaModu: AndroidScheduleMode.exactAllowWhileIdle,
      sahurZamani: tz.TZDateTime(istanbul, 2026, 2, 20, 5, 40),
    );
    final sonrakiGunImza = NotificationService.bildirimImzasi(
      vakitler,
      gun,
      planlamaModu: AndroidScheduleMode.exactAllowWhileIdle,
      sahurZamani: tz.TZDateTime(istanbul, 2026, 2, 21, 5, 40),
    );
    final ramazanDisiImza = NotificationService.bildirimImzasi(
      vakitler,
      gun,
      planlamaModu: AndroidScheduleMode.exactAllowWhileIdle,
      sahurZamani: null,
    );

    expect(ramazanImza, contains('|sahur:2026-02-20|'));
    expect(sonrakiGunImza, contains('|sahur:2026-02-21|'));
    expect(ramazanDisiImza, contains('|yok|'));
    expect(ramazanImza, isNot(equals(ramazanDisiImza)));
    expect(ramazanImza, isNot(equals(sonrakiGunImza)));
  });

  test(
      'guvenliZonedSchedule exact hatasında otomatik olarak inexact kipine düşer',
      () async {
    final istanbul = tz.getLocation('Europe/Istanbul');
    final tarih = tz.TZDateTime(istanbul, 2026, 11, 13, 13, 0);
    const detay = NotificationDetails(
      android: AndroidNotificationDetails('test', 'Test'),
    );

    final denenenKipler = <AndroidScheduleMode>[];
    final sonuc = await NotificationService.guvenliZonedSchedule(
      id: 2,
      title: 'Öğle',
      body: '13:00',
      scheduledDate: tarih,
      notificationDetails: detay,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      planlayici: ({
        required int id,
        required String title,
        required String body,
        required tz.TZDateTime scheduledDate,
        required NotificationDetails notificationDetails,
        required AndroidScheduleMode androidScheduleMode,
        String? payload,
        DateTimeComponents? matchDateTimeComponents,
      }) async {
        denenenKipler.add(androidScheduleMode);
        if (androidScheduleMode == AndroidScheduleMode.exactAllowWhileIdle) {
          throw PlatformException(
            code: 'exact_alarms_not_permitted',
            message: 'SecurityException: exact alarm izni yok',
          );
        }
      },
    );

    expect(denenenKipler, <AndroidScheduleMode>[
      AndroidScheduleMode.exactAllowWhileIdle,
      AndroidScheduleMode.inexactAllowWhileIdle,
    ]);
    expect(sonuc, AndroidScheduleMode.inexactAllowWhileIdle);

    final hataSonuc = await NotificationService.guvenliZonedSchedule(
      id: 3,
      title: 'İkindi',
      body: '15:30',
      scheduledDate: tarih,
      notificationDetails: detay,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      planlayici: ({
        required int id,
        required String title,
        required String body,
        required tz.TZDateTime scheduledDate,
        required NotificationDetails notificationDetails,
        required AndroidScheduleMode androidScheduleMode,
        String? payload,
        DateTimeComponents? matchDateTimeComponents,
      }) async {
        throw PlatformException(code: 'alarm_error', message: 'Başarısız');
      },
    );
    expect(hataSonuc, isNull);
  });

  test('detaylar Android küçük ikon, altın renk, largeIcon, ses/titreşim ve actions içerir',
      () async {
    final standart = NotificationService.detaylar();
    final android = standart.android;
    expect(android, isNotNull);
    expect(android!.channelId, 'ezan_vakitleri_kanal');
    expect(android.icon, 'ic_notification');
    expect(android.color, const Color(0xFFD4A853));
    expect(android.largeIcon, isA<DrawableResourceAndroidBitmap>());
    expect(
      (android.largeIcon! as DrawableResourceAndroidBitmap).data,
      'ic_notification_large',
    );
    expect(android.playSound, isTrue);
    expect(android.enableVibration, isTrue);
    expect(android.silent, isFalse);
    expect(android.actions, isNull);

    final hatirlatma = NotificationService.detaylar(aksiyonlar: true);
    final hatirlatmaAndroid = hatirlatma.android;
    expect(hatirlatmaAndroid, isNotNull);
    expect(hatirlatmaAndroid!.channelId, 'ezan_vakitleri_kanal');
    expect(hatirlatmaAndroid.icon, 'ic_notification');
    expect(hatirlatmaAndroid.color, const Color(0xFFD4A853));
    expect(
      hatirlatmaAndroid.largeIcon,
      isA<DrawableResourceAndroidBitmap>(),
    );
    expect(
      (hatirlatmaAndroid.largeIcon! as DrawableResourceAndroidBitmap).data,
      'ic_notification_large',
    );
    expect(hatirlatmaAndroid.playSound, isTrue);
    expect(hatirlatmaAndroid.enableVibration, isTrue);
    expect(hatirlatmaAndroid.silent, isFalse);
    expect(hatirlatmaAndroid.actions, isNotNull);
    expect(hatirlatmaAndroid.actions!.length, 1);
    expect(hatirlatmaAndroid.actions!.first.id, 'sessize_al');
  });

  test(
      'arkaPlanVakitleriniOku eski tek günlük önbellek yerine aylık önbellekten bugünü okur',
      () async {
    PrayerService.debugResetCaches();
    final bugun = PrayerService.turkiyeSimdi();
    final gun = bugun.day.toString().padLeft(2, '0');
    final ay = bugun.month.toString().padLeft(2, '0');
    final bugunIso = '${bugun.year}-$ay-$gun';
    final bugunDmy = '$gun.$ay.${bugun.year}';

    SharedPreferences.setMockInitialValues({
      'secili sehir': 'İSTANBUL',
      'cache_vakitler_sehir': 'ISTANBUL',
      'cache_vakitler_ayar': '13-1-0',
      'cache_vakitler_tarih': '2026-01-01',
      'cache_vakitler_json': jsonEncode({
        'Fajr': '04:00',
        'Sunrise': '05:30',
        'Dhuhr': '12:00',
        'Asr': '15:00',
        'Maghrib': '17:00',
        'Isha': '18:30',
        '_timezone': 'Europe/Istanbul',
      }),
      'cache_aylik_vakitler_sehir': 'ISTANBUL',
      'cache_aylik_vakitler_ayar': '13-1-0',
      'cache_aylik_vakitler_timezone': 'Europe/Istanbul',
      'cache_aylik_vakitler_json': jsonEncode([
        {
          'tarih': bugunDmy,
          'iso': bugunIso,
          'imsak': '06:15',
          'gunes': '07:45',
          'ogle': '13:05',
          'ikindi': '15:25',
          'aksam': '17:40',
          'yatsi': '19:10',
        },
      ]),
    });
    StorageService.debugReset();
    await StorageService.init();

    final vakitler = await arkaPlanVakitleriniOku();
    expect(vakitler, isNotNull);
    expect(vakitler!['Fajr'], '06:15');
    expect(vakitler['Dhuhr'], '13:05');
  });

  test('arkaPlanVakitleriniOku şehir seçilmemişse eski önbelleği döndürmez',
      () async {
    PrayerService.debugResetCaches();
    SharedPreferences.setMockInitialValues({
      'cache_vakitler_sehir': 'ANKARA',
      'cache_vakitler_ayar': '13-1-0',
      'cache_vakitler_tarih': '2026-01-01',
      'cache_vakitler_json': jsonEncode({'Fajr': '05:00'}),
    });
    StorageService.debugReset();
    await StorageService.init();

    final vakitler = await arkaPlanVakitleriniOku();
    expect(vakitler, isNull);
  });

  group('Çok günlük kesin tarihli vakit bildirimleri', () {
    test(
        'PrayerService.cachedUpcomingPrayerDays yalnızca bugünden itibaren sıralı günleri döner',
        () async {
      PrayerService.debugResetCaches();
      SharedPreferences.setMockInitialValues({
        'cache_aylik_vakitler_sehir': 'ISTANBUL',
        'cache_aylik_vakitler_ayar': '13-1-0',
        'cache_aylik_vakitler_timezone': 'Europe/Istanbul',
        'cache_aylik_vakitler_json': jsonEncode([
          {
            'tarih': '09.11.2026',
            'iso': '2026-11-09',
            'imsak': '06:05',
            'gunes': '07:35',
            'ogle': '13:02',
            'ikindi': '15:32',
            'aksam': '18:02',
            'yatsi': '19:32',
          },
          {
            'tarih': '11.11.2026',
            'iso': '2026-11-11',
            'imsak': '06:08',
            'gunes': '07:38',
            'ogle': '13:01',
            'ikindi': '15:30',
            'aksam': '17:59',
            'yatsi': '19:29',
          },
          {
            'tarih': '10.11.2026',
            'iso': '2026-11-10',
            'imsak': '06:06',
            'gunes': '07:36',
            'ogle': '13:01',
            'ikindi': '15:31',
            'aksam': '18:00',
            'yatsi': '19:30',
          },
        ]),
      });
      StorageService.debugReset();
      await StorageService.init();

      final gunler = await PrayerService.cachedUpcomingPrayerDays(
        'İSTANBUL',
        gunSayisi: 7,
        baslangicIso: '2026-11-10',
      );
      expect(gunler.length, 2);
      expect(gunler[0]['iso'], '2026-11-10');
      expect(gunler[0]['Fajr'], '06:06');
      expect(gunler[1]['iso'], '2026-11-11');
      expect(gunler[1]['Fajr'], '06:08');

      final bos = await PrayerService.cachedUpcomingPrayerDays(
        'ANKARA',
        baslangicIso: '2026-11-10',
      );
      expect(bos, isEmpty);
    });

    test(
        '7 günlük planda ilk 6 gün tek seferlik, 7. gün yedek tekrarlayıcı kurulur ve kayan saatler korunur',
        () async {
      final istanbul = tz.getLocation('Europe/Istanbul');
      tz.setLocalLocation(istanbul);
      await StorageService.saveVakitHatirlatmaDakika(10);

      final simdi = tz.TZDateTime(istanbul, 2026, 11, 9, 4, 0);
      final gunler = List<Map<String, dynamic>>.generate(7, (g) {
        final gunNo = 9 + g;
        final imsakDk = (10 + g * 2).toString().padLeft(2, '0');
        final aksamDk = (40 - g * 2).toString().padLeft(2, '0');
        return {
          'iso': '2026-11-${gunNo.toString().padLeft(2, '0')}',
          'Fajr': '06:$imsakDk',
          'Sunrise': '07:30',
          'Dhuhr': '13:00',
          'Asr': '15:30',
          'Maghrib': '17:$aksamDk',
          'Isha': '19:15',
        };
      });

      final plan = NotificationService.cokGunlukBildirimPlaniniHesapla(
        gunler,
        konum: istanbul,
        konumSimdi: simdi,
        simdi: simdi,
      );

      final imsak0 = plan.alarmlar.singleWhere(
        (a) => a.id == NotificationService.cokGunlukVakitId(0, 0),
      );
      final imsak5 = plan.alarmlar.singleWhere(
        (a) => a.id == NotificationService.cokGunlukVakitId(5, 0),
      );
      final imsak6 = plan.alarmlar.singleWhere(
        (a) => a.id == NotificationService.cokGunlukVakitId(6, 0),
      );
      final hatirlatma0 = plan.alarmlar.singleWhere(
        (a) => a.id == NotificationService.cokGunlukHatirlatmaId(0, 0),
      );
      final hatirlatma6 = plan.alarmlar.singleWhere(
        (a) => a.id == NotificationService.cokGunlukHatirlatmaId(6, 0),
      );
      final gunesHatirlatma0 = plan.alarmlar.singleWhere(
        (a) => a.id == NotificationService.cokGunlukHatirlatmaId(0, 1),
      );

      expect(imsak0.zaman, tz.TZDateTime(istanbul, 2026, 11, 9, 6, 10));
      expect(imsak0.tekrar, isNull);
      expect(imsak5.zaman, tz.TZDateTime(istanbul, 2026, 11, 14, 6, 20));
      expect(imsak5.tekrar, isNull);
      expect(imsak6.zaman, tz.TZDateTime(istanbul, 2026, 11, 15, 6, 22));
      expect(imsak6.tekrar, isNull);

      expect(hatirlatma0.zaman, tz.TZDateTime(istanbul, 2026, 11, 9, 6, 0));
      expect(hatirlatma0.tekrar, isNull);
      expect(hatirlatma0.hatirlatmaDakika, 10);
      expect(hatirlatma0.title, 'İmsak');
      expect(gunesHatirlatma0.title, 'Sabah Kerahati');
      expect(hatirlatma6.tekrar, isNull);
      expect(plan.alarmlar.every((a) => a.tekrar == null), isTrue);
    });

    test('bugunSessiz yalnızca bugünü atlar, yarın ve sonraki günler kurulur',
        () async {
      final istanbul = tz.getLocation('Europe/Istanbul');
      tz.setLocalLocation(istanbul);
      final simdi = tz.TZDateTime(istanbul, 2026, 11, 9, 4, 0);
      final gunler = [
        {
          'iso': '2026-11-09',
          'Fajr': '06:00',
          'Sunrise': '07:30',
          'Dhuhr': '13:00',
          'Asr': '15:30',
          'Maghrib': '18:00',
          'Isha': '19:30',
        },
        {
          'iso': '2026-11-10',
          'Fajr': '06:02',
          'Sunrise': '07:32',
          'Dhuhr': '13:01',
          'Asr': '15:29',
          'Maghrib': '17:58',
          'Isha': '19:28',
        },
      ];

      final plan = NotificationService.cokGunlukBildirimPlaniniHesapla(
        gunler,
        konum: istanbul,
        konumSimdi: simdi,
        simdi: simdi,
        bugunSessiz: const {2},
      );

      expect(
        plan.beklenenIdler.contains(NotificationService.cokGunlukVakitId(0, 2)),
        isFalse,
      );
      expect(
        plan.beklenenIdler.contains(NotificationService.cokGunlukVakitId(1, 2)),
        isTrue,
      );
    });

    test(
        'Cuma bildirimi açıkken Cuma gününde Cuma IDsi ve haftalık tekrar kullanılır',
        () async {
      final istanbul = tz.getLocation('Europe/Istanbul');
      tz.setLocalLocation(istanbul);
      await StorageService.saveCumaBildirimi(true);

      final simdi = tz.TZDateTime(istanbul, 2026, 11, 9, 4, 0);
      final gunler = List<Map<String, dynamic>>.generate(7, (g) {
        final gunNo = 9 + g;
        return {
          'iso': '2026-11-${gunNo.toString().padLeft(2, '0')}',
          'Fajr': '06:00',
          'Sunrise': '07:30',
          'Dhuhr': '13:00',
          'Asr': '15:30',
          'Maghrib': '18:00',
          'Isha': '19:30',
        };
      });

      final plan = NotificationService.cokGunlukBildirimPlaniniHesapla(
        gunler,
        konum: istanbul,
        konumSimdi: simdi,
        simdi: simdi,
      );

      expect(
        plan.beklenenIdler.contains(NotificationService.cokGunlukCumaId(4)),
        isTrue,
      );
      expect(
        plan.beklenenIdler.contains(NotificationService.cokGunlukVakitId(4, 2)),
        isFalse,
      );
      final cumaAlarm = plan.alarmlar.singleWhere(
        (a) => a.id == NotificationService.cokGunlukCumaId(4),
      );
      expect(cumaAlarm.tekrar, isNull);

      final sonPazartesiOgle = plan.alarmlar.singleWhere(
        (a) => a.id == NotificationService.cokGunlukVakitId(0, 2),
      );
      expect(sonPazartesiOgle.tekrar, isNull);
    });

    test('Sahur alarmı yalnızca Ramazan günlerinde tek seferlik planlanır ve maksGun sınırı çalışır',
        () async {
      final istanbul = tz.getLocation('Europe/Istanbul');
      tz.setLocalLocation(istanbul);
      await StorageService.saveSahurAlarmi(true);

      final simdi = tz.TZDateTime(istanbul, 2026, 3, 18, 3, 0);
      final gunler = [
        {
          'iso': '2026-03-18',
          'hicri': '29.09.1447',
          'Fajr': '05:30',
          'Sunrise': '07:00',
          'Dhuhr': '13:10',
          'Asr': '16:20',
          'Maghrib': '19:10',
          'Isha': '20:30',
        },
        {
          'iso': '2026-03-19',
          'hicri': '30.09.1447',
          'Fajr': '05:28',
          'Sunrise': '06:58',
          'Dhuhr': '13:10',
          'Asr': '16:20',
          'Maghrib': '19:11',
          'Isha': '20:31',
        },
        {
          'iso': '2026-03-20',
          'hicri': '01.10.1447',
          'Fajr': '05:26',
          'Sunrise': '06:56',
          'Dhuhr': '13:09',
          'Asr': '16:20',
          'Maghrib': '19:12',
          'Isha': '20:32',
        },
      ];

      final plan = NotificationService.cokGunlukBildirimPlaniniHesapla(
        gunler,
        konum: istanbul,
        konumSimdi: simdi,
        simdi: simdi,
        maksGun: 4,
      );

      final sahurlar = plan.alarmlar.where((a) => a.sahurMu).toList();
      expect(sahurlar.length, 2);
      expect(sahurlar.every((a) => a.tekrar == null), isTrue);
      expect(
        plan.beklenenIdler.contains(NotificationService.cokGunlukSahurId(2)),
        isFalse,
      );

      final sinirli = NotificationService.cokGunlukBildirimPlaniniHesapla(
        gunler,
        konum: istanbul,
        konumSimdi: simdi,
        simdi: simdi,
        maksGun: 2,
      );
      expect(
        sinirli.beklenenIdler.contains(NotificationService.cokGunlukVakitId(2, 0)),
        isFalse,
      );
    });

    test('bildirimImzasi cokGunlukImza parametresini mod etiketini bozmadan ekler',
        () {
      final istanbul = tz.getLocation('Europe/Istanbul');
      tz.setLocalLocation(istanbul);
      final gun = tz.TZDateTime(istanbul, 2026, 11, 13, 10, 0);
      final vakitler = <String, dynamic>{
        'Fajr': '06:00',
        'Sunrise': '07:30',
        'Dhuhr': '13:00',
        'Asr': '15:30',
        'Maghrib': '18:00',
        'Isha': '19:30',
        '_timezone': 'Europe/Istanbul',
      };

      final tekImza = NotificationService.bildirimImzasi(
        vakitler,
        gun,
        planlamaModu: AndroidScheduleMode.exactAllowWhileIdle,
      );
      final cokImza = NotificationService.bildirimImzasi(
        vakitler,
        gun,
        planlamaModu: AndroidScheduleMode.exactAllowWhileIdle,
        cokGunlukImza: 'multi:7:0|2026-11-13',
      );

      expect(cokImza, isNot(equals(tekImza)));
      expect(cokImza.contains('multi:7:0|2026-11-13'), isTrue);
      expect(cokImza.endsWith('|exact'), isTrue);
    });

    test(
        'gunlukImza aynı gün içinde vakitler geçtikçe değişmez',
        () {
      final istanbul = tz.getLocation('Europe/Istanbul');
      tz.setLocalLocation(istanbul);
      final gunler = List<Map<String, dynamic>>.generate(3, (g) {
        final gunNo = 9 + g;
        return {
          'iso': '2026-11-${gunNo.toString().padLeft(2, '0')}',
          'Fajr': '06:00',
          'Sunrise': '07:30',
          'Dhuhr': '13:00',
          'Asr': '15:30',
          'Maghrib': '18:00',
          'Isha': '19:30',
        };
      });

      final sabahPlan = NotificationService.cokGunlukBildirimPlaniniHesapla(
        gunler,
        konum: istanbul,
        konumSimdi: tz.TZDateTime(istanbul, 2026, 11, 9, 5, 0),
        simdi: tz.TZDateTime(istanbul, 2026, 11, 9, 5, 0),
      );
      final ogledenSonraPlan = NotificationService.cokGunlukBildirimPlaniniHesapla(
        gunler,
        konum: istanbul,
        konumSimdi: tz.TZDateTime(istanbul, 2026, 11, 9, 14, 0),
        simdi: tz.TZDateTime(istanbul, 2026, 11, 9, 14, 0),
      );

      expect(sabahPlan.gunlukImza, equals(ogledenSonraPlan.gunlukImza));
      expect(
        ogledenSonraPlan.beklenenIdler.length,
        lessThan(sabahPlan.beklenenIdler.length),
      );
    });

    test(
        'bugunuCokGunlukListeyeEkle yarından başlayan listeye bugünü ekler',
        () {
      final bugun = {
        'Fajr': '06:00',
        'Sunrise': '07:30',
        'Dhuhr': '13:00',
        'Asr': '15:30',
        'Maghrib': '18:00',
        'Isha': '19:30',
      };
      final yarindanBaslayan = [
        {
          'iso': '2026-11-10',
          'Fajr': '06:01',
          'Sunrise': '07:31',
          'Dhuhr': '13:00',
          'Asr': '15:29',
          'Maghrib': '17:59',
          'Isha': '19:29',
        },
        {
          'iso': '2026-11-11',
          'Fajr': '06:02',
          'Sunrise': '07:32',
          'Dhuhr': '13:00',
          'Asr': '15:28',
          'Maghrib': '17:58',
          'Isha': '19:28',
        },
      ];

      final birlesik = NotificationService.bugunuCokGunlukListeyeEkle(
        bugun,
        yarindanBaslayan,
        '2026-11-09',
      );
      expect(birlesik.length, 3);
      expect(birlesik.first['iso'], '2026-11-09');
      expect(birlesik.first['Fajr'], '06:00');
    });

    test('hatirlatmaDetaylari timeoutAfter değerini hatırlatma süresine göre ayarlar',
        () {
      expect(
        NotificationService.hatirlatmaDetaylari(hatirlatmaDk: 5)
            .android
            ?.timeoutAfter,
        300000,
      );
      expect(
        NotificationService.hatirlatmaDetaylari(hatirlatmaDk: 15)
            .android
            ?.timeoutAfter,
        900000,
      );
      expect(
        NotificationService.hatirlatmaDetaylari(hatirlatmaDk: 0)
            .android
            ?.timeoutAfter,
        isNull,
      );
      expect(NotificationService.detaylar().android?.timeoutAfter, isNull);
    });

    test('aktifHatirlatmaSilinmeliMi 6 vakit, gece yarısı ve ana vakit ID durumlarını doğru değerlendirir',
        () {
      final istanbul = tz.getLocation('Europe/Istanbul');
      tz.setLocalLocation(istanbul);
      final vakitler = <String, dynamic>{
        'Fajr': '06:00',
        'Sunrise': '07:30',
        'Dhuhr': '13:00',
        'Asr': '15:30',
        'Maghrib': '18:00',
        'Isha': '19:30',
      };
      final saatler = [
        (6, 0),
        (7, 30),
        (13, 0),
        (15, 30),
        (18, 0),
        (19, 30),
      ];

      for (var i = 0; i < 6; i++) {
        final (saat, dakika) = saatler[i];
        final vakitZamani = tz.TZDateTime(istanbul, 2026, 11, 9, saat, dakika);
        final pencereIcinde = vakitZamani.subtract(const Duration(minutes: 5));
        final vakitGecti = vakitZamani.add(const Duration(minutes: 1));
        final id = NotificationService.cokGunlukHatirlatmaId(0, i);

        expect(
          NotificationService.aktifHatirlatmaSilinmeliMi(
            id: id,
            vakitler: vakitler,
            konum: istanbul,
            konumSimdi: pencereIcinde,
            simdi: pencereIcinde,
            hatirlatmaDakika: 10,
          ),
          isFalse,
          reason: 'Vakit $i pencere içinde silinmemeli',
        );

        expect(
          NotificationService.aktifHatirlatmaSilinmeliMi(
            id: id,
            vakitler: vakitler,
            konum: istanbul,
            konumSimdi: vakitZamani,
            simdi: vakitZamani,
            hatirlatmaDakika: 10,
          ),
          isTrue,
          reason: 'Vakit $i girdiğinde silinmeli',
        );

        expect(
          NotificationService.aktifHatirlatmaSilinmeliMi(
            id: id,
            vakitler: vakitler,
            konum: istanbul,
            konumSimdi: vakitGecti,
            simdi: vakitGecti,
            hatirlatmaDakika: 10,
          ),
          isTrue,
          reason: 'Vakit $i geçtikten sonra silinmeli',
        );
      }

      final geceYarisiOncesi = tz.TZDateTime(istanbul, 2026, 11, 9, 23, 57);
      final geceYarisiVakitler = <String, dynamic>{
        'Fajr': '00:02',
        'Sunrise': '05:30',
        'Dhuhr': '12:00',
        'Asr': '15:00',
        'Maghrib': '18:00',
        'Isha': '19:30',
      };
      expect(
        NotificationService.aktifHatirlatmaSilinmeliMi(
          id: NotificationService.cokGunlukHatirlatmaId(0, 0),
          vakitler: geceYarisiVakitler,
          konum: istanbul,
          konumSimdi: geceYarisiOncesi,
          simdi: geceYarisiOncesi,
          hatirlatmaDakika: 10,
        ),
        isFalse,
      );

      final gunesZamani = tz.TZDateTime(istanbul, 2026, 11, 9, 7, 35);
      expect(
        NotificationService.aktifHatirlatmaSilinmeliMi(
          id: NotificationService.cokGunlukVakitId(0, 1),
          vakitler: vakitler,
          konum: istanbul,
          konumSimdi: gunesZamani,
          simdi: gunesZamani,
          hatirlatmaDakika: 10,
        ),
        isFalse,
      );
    });

    test(
        'Gece yarısı sonrası imsak hatırlatması hedef ISO olarak ertesi günü yazar ve yarın sessize alınırsa bir sonraki güne kaydırır',
        () async {
      final istanbul = tz.getLocation('Europe/Istanbul');
      tz.setLocalLocation(istanbul);
      await StorageService.saveVakitHatirlatmaDakika(30);

      final vakitler = <String, dynamic>{
        'Fajr': '00:20',
        'Sunrise': '05:30',
        'Dhuhr': '13:00',
        'Asr': '16:30',
        'Maghrib': '20:00',
        'Isha': '21:30',
        '_timezone': 'Europe/Istanbul',
      };

      final oncekiAn = tz.TZDateTime(istanbul, 2026, 6, 15, 23, 45);
      final oncekiPlan = NotificationService.bildirimPlaniniHesapla(
        vakitler,
        konum: istanbul,
        konumSimdi: oncekiAn,
        simdi: oncekiAn,
      );
      final oncekiImza = NotificationService.bildirimImzasi(
        vakitler,
        oncekiAn,
        planlamaModu: AndroidScheduleMode.exactAllowWhileIdle,
      );

      expect(oncekiPlan.hatirlatmaHedefIsolari[0], '2026-06-16');

      await StorageService.vakitSessizeAl(0, gunIso: '2026-06-16');

      final sessizAn = tz.TZDateTime(istanbul, 2026, 6, 15, 23, 55);
      final sessizPlan = NotificationService.bildirimPlaniniHesapla(
        vakitler,
        konum: istanbul,
        konumSimdi: sessizAn,
        simdi: sessizAn,
      );
      final sessizImza = NotificationService.bildirimImzasi(
        vakitler,
        sessizAn,
        planlamaModu: AndroidScheduleMode.exactAllowWhileIdle,
      );

      final imsakPlani = sessizPlan.vakitPlanlari.singleWhere((p) => p.index == 0);
      expect(imsakPlani.zaman, tz.TZDateTime(istanbul, 2026, 6, 17, 0, 20));
      expect(sessizPlan.tekSeferlikIdler, contains(0));
      expect(sessizImza, isNot(equals(oncekiImza)));
    });
  });
}
