import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:zikirmatik/hicri_takvim.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_gorsel.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_service.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_takip_servisi.dart';
import 'package:zikirmatik/kamu_spotu_page.dart';
import 'package:zikirmatik/kerahat_service.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/notification_service.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/sonraki_vakit.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/vakit_bildirim_metni.dart';
import 'package:zikirmatik/widgets/app_drawer_host.dart';
import 'package:zikirmatik/widgets/home/kerahat_summary.dart';
import 'package:zikirmatik/widgets/home/next_prayer_hero.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    PrayerService.debugResetCaches();
    KamuSpotuTakipServisi.debugReset();
    await StorageService.init();
    await KamuSpotuTakipServisi.init();
    LanguageManager.init('tr');
  });

  tearDown(() {
    LanguageManager.init('tr');
    PrayerService.httpClient = http.Client();
    PrayerService.debugResetCaches();
  });

  group('vakitBildirimBasligi 18 dil şablonu', () {
    test('hiçbir dilde {vakit} yer tutucusu kalmaz ve AR/NL doğrudur', () {
      for (final dil in dunyaDilleriMap.keys) {
        LanguageManager.init(dil);
        for (var i = 2; i <= 5; i++) {
          final baslik = vakitBildirimBasligi(i);
          expect(baslik.contains('{vakit}'), isFalse, reason: '$dil/$i');
          expect(baslik.trim(), isNotEmpty, reason: '$dil/$i');
        }
      }

      LanguageManager.init('ar');
      expect(vakitBildirimBasligi(2), 'حان وقت صلاة الظهر. 📿');

      LanguageManager.init('nl');
      expect(vakitBildirimBasligi(2), 'De gebedstijd voor Dhuhr is aangebroken. 📿');
    });
  });

  group('KamuSpotu doğrulama ve arama', () {
    test('Infinity ve NaN maliyet çökmez ve önbelleği bozmaz', () async {
      await KamuSpotuTakipServisi.takipBaslat(
        'sigara',
        gunlukMaliyet: double.infinity,
      );
      await KamuSpotuTakipServisi.takipBaslat(
        'alkol',
        gunlukMaliyet: double.nan,
      );
      await KamuSpotuTakipServisi.takipBaslat('kumar', gunlukMaliyet: 50);

      expect(KamuSpotuTakipServisi.takipBul('sigara')?.gunlukMaliyet, 0);
      expect(KamuSpotuTakipServisi.takipBul('alkol')?.gunlukMaliyet, 0);
      expect(KamuSpotuTakipServisi.takipBul('kumar')?.gunlukMaliyet, 50);

      final bozuk = BirakmaTakibi.fromJson('x', {
        'baslangicZamani': DateTime(2026, 1, 1).toIso8601String(),
        'gunlukMaliyet': double.infinity,
      });
      expect(bozuk.gunlukMaliyet, 0);
      expect(bozuk.birikenTasarruf(DateTime(2026, 1, 5)), 0);
    });

    testWidgets('KamuSpotuPage binlik/ondalık ayracı doğru çözer', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const KamuSpotuPage(),
        ),
      );
      await tester.pumpAndSettle();

      final kart = find.byKey(const Key('kamu_spotu_karti_sigara'));
      final dikeyScroll = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axis == Axis.vertical,
      );
      await tester.scrollUntilVisible(kart, 250, scrollable: dikeyScroll.first);
      await tester.tap(kart);
      await tester.pumpAndSettle();

      final input = find.byKey(const Key('kamu_spotu_maliyet_input_sigara'));
      expect(input, findsOneWidget);
      await tester.enterText(input, '1.250,50');
      await tester.pump();

      final buton = find.byKey(const Key('kamu_spotu_takip_baslat_sigara'));
      await tester.ensureVisible(buton);
      await tester.tap(buton);
      await tester.pumpAndSettle();

      expect(KamuSpotuTakipServisi.takipBul('sigara')?.gunlukMaliyet, 1250.5);
    });

    test('gununSpotu ay ve yıl geçişlerinde kesintisiz ilerler', () {
      LanguageManager.init('tr');
      final liste = KamuSpotuService.tumu;
      final subatSonu = KamuSpotuService.gununSpotu(tarih: DateTime(2026, 2, 28))!;
      final martBasi = KamuSpotuService.gununSpotu(tarih: DateTime(2026, 3, 1))!;
      final yilSonu = KamuSpotuService.gununSpotu(tarih: DateTime(2026, 12, 31))!;
      final yilBasi = KamuSpotuService.gununSpotu(tarih: DateTime(2027, 1, 1))!;

      final i1 = liste.indexWhere((s) => s.id == subatSonu.id);
      final i2 = liste.indexWhere((s) => s.id == martBasi.id);
      expect(i2, (i1 + 1) % liste.length);

      final y1 = liste.indexWhere((s) => s.id == yilSonu.id);
      final y2 = liste.indexWhere((s) => s.id == yilBasi.id);
      expect(y2, (y1 + 1) % liste.length);
    });

    test('Farsça/Urduca ی ve ک harfleri Arapça ي ve ك ile eşleşir', () {
      LanguageManager.init('fa');
      final sonuc = KamuSpotuService.ara('ك', dil: 'fa');
      expect(sonuc, isNotEmpty);

      final sonucYeh = KamuSpotuService.ara('ي', dil: 'fa');
      expect(sonucYeh, isNotEmpty);
    });

    testWidgets('KamuSpotu kartı ar dilindeyken açık en dili için LTR olur', (
      tester,
    ) async {
      LanguageManager.init('ar');
      final enSpot = KamuSpotuService.idIleBul('sigara')!;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: KamuSpotuListeKarti(
              spot: enSpot,
              dil: 'en',
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        Directionality.of(tester.element(find.text(enSpot.en.baslik))),
        TextDirection.ltr,
      );
    });
  });

  group('Zaman dilimi, DST ve kerahat kenar durumları', () {
    test('sehirDuvarSaati hedef bölgenin tz.TZDateTime ofsetini korur', () {
      final berlin = tz.getLocation('Europe/Berlin');
      final yaz = tz.TZDateTime(berlin, 2026, 10, 25, 0, 30);
      final ikinciGecis = yaz.add(const Duration(hours: 3));
      final sonuc = sehirDuvarSaati(
        {'_timezone': 'Europe/Berlin'},
        simdi: ikinciGecis,
      );

      expect(sonuc, isA<tz.TZDateTime>());
      expect(sonuc.hour, 2);
      expect(sonuc.minute, 30);
      expect(sonuc.timeZoneOffset, const Duration(hours: 1));
    });

    testWidgets('KerahatSummary gece yarısını saran aralıkta aktif olur', (
      tester,
    ) async {
      final kerahat = KerahatVakitleri.hesapla(const {
        'Sunrise': '04:00',
        'Dhuhr': '13:00',
        'Maghrib': '00:15',
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: KerahatSummary(
              kerahat: kerahat,
              vakitler: const {
                'Sunrise': '04:00',
                'Dhuhr': '13:00',
                'Maghrib': '00:15',
              },
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.textContaining('23:30'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('NextPrayerHero gece yarısı sonrası iftarı atlamaz', (
      tester,
    ) async {
      await StorageService.saveRamazanModu(true);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: NextPrayerHero(
              vakitler: const {
                'Fajr': '03:00',
                'Sunrise': '04:30',
                'Dhuhr': '13:00',
                'Asr': '17:00',
                'Maghrib': '00:10',
                'Isha': '01:30',
              },
              yukleniyor: false,
              hataMesaji: '',
              seciliSehir: 'Helsinki',
              onRetry: () {},
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('NotificationService ve StorageService düzeltmeleri', () {
    test('bugunuCokGunlukListeyeEkle eski tarihli veriyi bugüne etiketlemez', () {
      final sonuc = NotificationService.bugunuCokGunlukListeyeEkle(
        const {'iso': '2026-12-18', 'Fajr': '06:00', 'Dhuhr': '12:45'},
        const [
          {'iso': '2026-12-20', 'Fajr': '06:02', 'Dhuhr': '12:46'},
          {'iso': '2026-12-21', 'Fajr': '06:03', 'Dhuhr': '12:47'},
        ],
        '2026-12-19',
      );

      expect(sonuc.length, 2);
      expect(sonuc.first['iso'], '2026-12-20');
    });

    test('guvenliZonedSchedule geçmişe düşen tek seferlik alarmı atlar', () async {
      final istanbul = tz.getLocation('Europe/Istanbul');
      final gecmis = tz.TZDateTime(istanbul, 2026, 12, 19, 10, 0);
      final simdi = tz.TZDateTime(istanbul, 2026, 12, 19, 10, 0);
      var cagrildi = false;

      final sonuc = await NotificationService.guvenliZonedSchedule(
        id: 100,
        title: 'Test',
        body: 'Test',
        scheduledDate: gecmis,
        notificationDetails: NotificationService.detaylar(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        simdiGetir: () => simdi,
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
          cagrildi = true;
        },
      );

      expect(cagrildi, isFalse);
      expect(sonuc, AndroidScheduleMode.exactAllowWhileIdle);
    });

    test('vakitSessizeAl ve bugunSessizVakitler gunIso parametresini kullanır', () async {
      await StorageService.vakitSessizeAl(5, gunIso: '2026-12-18');
      expect(StorageService.bugunSessizVakitler(gunIso: '2026-12-18'), {5});
      expect(StorageService.bugunSessizVakitler(gunIso: '2026-12-19'), isEmpty);
    });

    test('saveZikirSayaci aktif olmayan zikir için Zikir Sayisi anahtarını ezmez', () async {
      await StorageService.saveZikirDurumu(
        aktifZikir: 'subhanallah',
        sayaclar: {'subhanallah': 33, 'elhamdulillah': 10},
        toplamZikir: 43,
      );
      await StorageService.saveZikirSayaci('elhamdulillah', 20);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('Zikir Sayisi'), 33);
      expect(StorageService.zikirSayaciFor('elhamdulillah'), 20);
    });

    test('resmiHicri şehir uyumsuzluğunda kullanılmaz', () async {
      final bugun = DateTime(2026, 12, 19);
      final iso = StorageService.gunAnahtari(bugun);
      await StorageService.saveResmiHicri(
        iso: iso,
        gun: 9,
        ay: 7,
        yil: 1448,
        sehir: 'İSTANBUL',
      );

      final ist = bugunHicri(referansTarih: bugun, sehir: 'İSTANBUL');
      expect(ist.gun, 9);
      expect(ist.ay, 7);

      final lon = bugunHicri(referansTarih: bugun, sehir: 'LONDON');
      final beklenen = kaydirmaliHicriTariheCevir(bugun);
      expect(lon.gun, beklenen.gun);
      expect(lon.ay, beklenen.ay);
    });
  });

  group('PrayerService ve AppDrawerHost', () {
    test('atomik disk önbelleği yazılır ve eski anahtarlarla geri uyumludur', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cache_vakitler_sehir', 'ANKARA');
      await prefs.setString('cache_vakitler_ayar', '13-1-0');
      await prefs.setString('cache_vakitler_tarih', '2026-12-19');
      await prefs.setString(
        'cache_vakitler_json',
        jsonEncode({'Fajr': '06:30', '_timezone': 'Europe/Istanbul'}),
      );

      final eski = await PrayerService.cachedPrayerTimes('ANKARA', anyDate: true);
      expect(eski?['Fajr'], '06:30');

      final gecici = Directory.systemTemp.createTempSync('paket_v1358_');
      addTearDown(() {
        if (gecici.existsSync()) gecici.deleteSync(recursive: true);
      });
      PrayerService.debugPaketDiziniGetir = () async => gecici;
      PrayerService.debugSunniSimdi = DateTime(2026, 12, 19, 10, 0);
      final hataliPaket = jsonEncode({
        'yil': 2026,
        'iller': {
          '9541': [
            ['2026-02-31', '06:00', '07:30', '13:00', '15:30', '18:00', '19:30'],
          ],
        },
      });
      final gzipBytes = gzip.encode(utf8.encode(hataliPaket));
      PrayerService.httpClient = MockClient((req) async {
        if (req.url.toString().contains('tr_2026.json.gz')) {
          return http.Response.bytes(gzipBytes, 200);
        }
        return http.Response('err', 404);
      });

      await expectLater(
        PrayerService.fetchMonthlyPrayerTimes('İSTANBUL', force: true),
        throwsA(isA<Exception>()),
      );
    });

    testWidgets('AppDrawerHost kapanma animasyonunda IgnorePointer aktif olur', (
      tester,
    ) async {
      final key = GlobalKey<AppDrawerHostState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: AppDrawerHost(
              key: key,
              drawer: const ColoredBox(color: Colors.black),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );

      key.currentState!.openDrawer();
      await tester.pumpAndSettle();
      key.currentState!.closeDrawer();
      await tester.pump(const Duration(milliseconds: 50));

      final ignoreWidgets = tester.widgetList<IgnorePointer>(
        find.byType(IgnorePointer),
      );
      expect(ignoreWidgets.any((w) => w.ignoring), isTrue);
    });
  });
}
