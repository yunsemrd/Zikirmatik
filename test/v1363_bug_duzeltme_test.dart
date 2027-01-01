import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:zikirmatik/clock_service.dart';
import 'package:zikirmatik/esmaul_husna_page.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/location_service.dart';
import 'package:zikirmatik/notification_service.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/qibla_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/app_dialogs.dart';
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
    KonumServisi.debugReset();
    NotificationService.debugResetIzinKancalari();
    PrayerService.debugResetCaches();
    await StorageService.init();
    LanguageManager.init('tr');
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
  });

  tearDown(() {
    KonumServisi.debugReset();
    NotificationService.debugResetIzinKancalari();
    PrayerService.httpClient = http.Client();
    PrayerService.debugResetCaches();
    LanguageManager.init('tr');
  });

  group('pusulaYonuHesapla egim kararliligi', () {
    test('duz tutusta kuzeye bakarken 0 derece verir', () {
      final yon = pusulaYonuHesapla(
        ax: 0,
        ay: 0,
        az: 9.81,
        mx: 0,
        my: 40,
        mz: -20,
      );
      expect(yon, isNotNull);
      expect(kisaAciFarki(0, yon!).abs(), lessThan(0.5));
    });

    test('yatay telefonda 20 derece saga veya sola egimde 90 derece sicramaz', () {
      final rad = 20 * math.pi / 180;
      final yon = pusulaYonuHesapla(
        ax: 9.81 * math.sin(rad),
        ay: 0,
        az: 9.81 * math.cos(rad),
        mx: 0,
        my: 40,
        mz: 0,
      );
      expect(yon, isNotNull);
      expect(kisaAciFarki(0, yon!).abs(), lessThan(1.0));
    });

    test('yatay telefonda ust kenar 20 derece asagi egildiginde 180 derece donmez', () {
      final rad = 20 * math.pi / 180;
      final yon = pusulaYonuHesapla(
        ax: 0,
        ay: -9.81 * math.sin(rad),
        az: 9.81 * math.cos(rad),
        mx: 0,
        my: 40,
        mz: 0,
      );
      expect(yon, isNotNull);
      expect(kisaAciFarki(0, yon!).abs(), lessThan(1.0));
    });

    test('dik tutusta kamera kuzeye ve doguya bakarken dogru yonu verir', () {
      final kuzey = pusulaYonuHesapla(
        ax: 0,
        ay: 9.81,
        az: 0,
        mx: 0,
        my: 0,
        mz: -40,
      );
      expect(kuzey, isNotNull);
      expect(kisaAciFarki(0, kuzey!).abs(), lessThan(0.5));

      final dogu = pusulaYonuHesapla(
        ax: 0,
        ay: 9.81,
        az: 0,
        mx: -40,
        my: 0,
        mz: 0,
      );
      expect(dogu, isNotNull);
      expect(kisaAciFarki(90, dogu!).abs(), lessThan(0.5));
    });
  });

  group('NextPrayerHero ve oncekiVakitZamaniHesapla saat dilimi uyumu', () {
    test('farkli saat diliminde TZDateTime korunur ve bir onceki gun duvar saati kullanilir', () {
      final ny = tz.getLocation('America/New_York');
      final simdi = tz.TZDateTime(ny, 2026, 3, 8, 3, 30);
      final sonraki = tz.TZDateTime(ny, 2026, 3, 8, 6, 0);

      final onceki = oncekiVakitZamaniHesapla(simdi, sonraki, 20 * 60 + 15);
      expect(onceki, isA<tz.TZDateTime>());
      final oncekiTz = onceki as tz.TZDateTime;
      expect(oncekiTz.location.name, 'America/New_York');
      expect(oncekiTz.year, 2026);
      expect(oncekiTz.month, 3);
      expect(oncekiTz.day, 7);
      expect(oncekiTz.hour, 20);
      expect(oncekiTz.minute, 15);
      expect(oncekiTz.isBefore(sonraki), isTrue);
    });

    testWidgets('NextPrayerHero farkli saat diliminde ilerleme cubugunu gecerli aralikta tutar', (tester) async {
      final tokyo = tz.getLocation('Asia/Tokyo');
      final tokyoSimdi = tz.TZDateTime.now(tokyo);
      final oncekiDk = (tokyoSimdi.hour * 60 + tokyoSimdi.minute - 30 + 1440) % 1440;
      final sonrakiDk = (tokyoSimdi.hour * 60 + tokyoSimdi.minute + 30) % 1440;
      String fmt(int dk) =>
          '${(dk ~/ 60).toString().padLeft(2, '0')}:${(dk % 60).toString().padLeft(2, '0')}';

      final vakitler = <String, dynamic>{
        '_timezone': 'Asia/Tokyo',
        'Fajr': '04:00',
        'Sunrise': '05:30',
        'Dhuhr': fmt(oncekiDk),
        'Asr': fmt(sonrakiDk),
        'Maghrib': '22:00',
        'Isha': '23:30',
      };

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: NextPrayerHero(
              vakitler: vakitler,
              yukleniyor: false,
              hataMesaji: '',
              seciliSehir: 'TOKYO',
              onRetry: () {},
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, isNotNull);
      expect(bar.value!, inInclusiveRange(0.0, 1.0));
    });
  });

  testWidgets('ClockService paused sonrasi tum dinleyiciler ayrilip resumed olunca yeni dinleyicide devam eder', (tester) async {
    var degisim = 0;
    void dinleyici1() => degisim++;
    void dinleyici2() => degisim++;

    ClockService.instance.simdi.addListener(dinleyici1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    ClockService.instance.simdi.removeListener(dinleyici1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    degisim = 0;
    ClockService.instance.simdi.addListener(dinleyici2);
    await tester.pump(const Duration(milliseconds: 1200));
    ClockService.instance.simdi.removeListener(dinleyici2);

    expect(degisim, greaterThanOrEqualTo(1));
  });

  testWidgets('sehirSeciciAc GPS ve manuel secim yarisinda tek secim yapar ve cift pop yapmaz', (tester) async {
    final konumTamamlayici = Completer<KonumBilgisi?>();
    KonumServisi.debugServisEtkinMi = () async => true;
    KonumServisi.debugIzinDurumu = () async => KonumIzni.izinli;
    KonumServisi.debugGuncelKonum = () => konumTamamlayici.future;

    final secilenler = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => AppDialogs.sehirSeciciAc(
                context: context,
                seciliSehir: 'İSTANBUL',
                onSehirSecildi: secilenler.add,
              ),
              child: const Text('AC'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('AC'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(ceviri('gps_ile_bul')));
    await tester.pump();

    await tester.enterText(find.byType(TextField).first, 'ANKARA');
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 250));

    await tester.tap(find.text('ANKARA').last);
    await tester.pump();

    konumTamamlayici.complete(
      KonumBilgisi(lat: 41.01, lon: 28.97, zaman: DateTime.now()),
    );
    await tester.pumpAndSettle();

    expect(secilenler, ['ANKARA']);
    expect(find.text('AC'), findsOneWidget);
  });

  testWidgets('EsmaulHusnaPage favori secilip hemen kapatilsa da kaydedilir', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EsmaulHusnaPage(),
                ),
              ),
              child: const Text('ESMA_AC'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('ESMA_AC'));
    await tester.pumpAndSettle();

    final ilkKart = find.byKey(const ValueKey<int>(1));
    expect(ilkKart, findsOneWidget);
    final favoriButon = find.descendant(
      of: ilkKart,
      matching: find.bySemanticsLabel(ceviri('favori_ekle')),
    );
    await tester.tap(favoriButon);
    Navigator.of(tester.element(find.byType(EsmaulHusnaPage))).pop();
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(favoriEsmalarKey), ['1']);
  });

  test('PrayerService gec donen koordinat yaniti sehir degistikten sonra cache ve resmi hicriyi ezmez', () async {
    final yanitTamamlayici = Completer<http.Response>();
    PrayerService.httpClient = MockClient((_) => yanitTamamlayici.future);

    final istek = PrayerService.fetchPrayerTimes('41.01, 28.97');
    await Future<void>.delayed(Duration.zero);

    final prefs = await SharedPreferences.getInstance();
    const yeniSehirOnbellek =
        '{"sehir":"ANKARA","ayar":"13-1-0","tarih":"2026-12-20","veri":{"imsak":"06:00"}}';
    await prefs.setString('cache_vakitler_atomik_v1', yeniSehirOnbellek);
    await StorageService.saveResmiHicri(
      iso: '2026-12-20',
      gun: 10,
      ay: 7,
      yil: 1448,
      sehir: 'ANKARA',
    );
    PrayerService.httpClient = MockClient((_) async => http.Response('', 500));
    try {
      await PrayerService.fetchPrayerTimes('ANKARA');
    } catch (_) {}

    final gecYanitGovde = json.encode({
      'code': 200,
      'data': {
        'timings': {
          'Fajr': '05:11',
          'Sunrise': '06:44',
          'Dhuhr': '12:55',
          'Asr': '15:33',
          'Maghrib': '17:44',
          'Isha': '19:11',
        },
        'date': {
          'readable': '20 Dec 2026',
          'gregorian': {'date': '20-12-2026'},
          'hijri': {'day': '15', 'month': {'number': 8}, 'year': '1448'},
        },
        'meta': {'timezone': 'Europe/Istanbul'},
      },
    });
    yanitTamamlayici.complete(http.Response(gecYanitGovde, 200));
    await istek;

    expect(prefs.getString('cache_vakitler_atomik_v1'), yeniSehirOnbellek);
    final hicri = StorageService.resmiHicri();
    expect(hicri?.gun, 10);
    expect(hicri?.ay, 7);
    expect(hicri?.sehir, 'ANKARA');
  });

  group('Bildirim duzeltmeleri', () {
    test('aktifHatirlatmaSilinmeliMi tek gunluk yedek ID 20..25 araligini kapsar', () {
      final istanbul = tz.getLocation('Europe/Istanbul');
      final konumSimdi = tz.TZDateTime(istanbul, 2026, 6, 1, 14, 0);
      final vakitler = <String, dynamic>{
        'Fajr': '04:00',
        'Sunrise': '05:30',
        'Dhuhr': '13:00',
        'Asr': '17:00',
        'Maghrib': '20:30',
        'Isha': '22:00',
      };

      expect(
        NotificationService.aktifHatirlatmaSilinmeliMi(
          id: 22,
          vakitler: vakitler,
          konum: istanbul,
          konumSimdi: konumSimdi,
          simdi: konumSimdi,
          hatirlatmaDakika: 30,
        ),
        isTrue,
      );

      final asrPenceresi = tz.TZDateTime(istanbul, 2026, 6, 1, 16, 45);
      expect(
        NotificationService.aktifHatirlatmaSilinmeliMi(
          id: 23,
          vakitler: vakitler,
          konum: istanbul,
          konumSimdi: asrPenceresi,
          simdi: asrPenceresi,
          hatirlatmaDakika: 30,
        ),
        isFalse,
      );
    });

    test('shouldRefreshNotifications sehir saat dilimini dikkate alir', () async {
      final tokyo = tz.getLocation('Asia/Tokyo');
      final tokyoSimdi = tz.TZDateTime.now(tokyo);
      final tokyoBugun =
          '${tokyoSimdi.year.toString().padLeft(4, '0')}-'
          '${tokyoSimdi.month.toString().padLeft(2, '0')}-'
          '${tokyoSimdi.day.toString().padLeft(2, '0')}';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('son_bildirim_tarihi', tokyoBugun);

      expect(
        await NotificationService.shouldRefreshNotifications(
          vakitler: {'_timezone': 'Asia/Tokyo'},
        ),
        isFalse,
      );

      await prefs.setString('son_bildirim_tarihi', '2000-01-01');
      expect(
        await NotificationService.shouldRefreshNotifications(
          vakitler: {'_timezone': 'Asia/Tokyo'},
        ),
        isTrue,
      );
    });

    test('bildirimPayloadCoz ve cok gunluk plan tarihli payload ile gun bazli sessize almayi destekler', () async {
      expect(bildirimPayloadCoz('vakit:2'), (index: 2, hedefIso: null));
      expect(
        bildirimPayloadCoz('vakit:0:2026-06-02'),
        (index: 0, hedefIso: '2026-06-02'),
      );
      expect(bildirimPayloadCoz('vakit:6:2026-06-02'), isNull);
      expect(bildirimPayloadCoz('vakit:0:gecersiz'), isNull);

      await StorageService.saveVakitHatirlatmaDakika(30);
      await StorageService.vakitSessizeAl(0, gunIso: '2026-06-02');

      final istanbul = tz.getLocation('Europe/Istanbul');
      final simdi = tz.TZDateTime(istanbul, 2026, 6, 1, 10, 0);
      final gunler = <Map<String, dynamic>>[
        {
          'iso': '2026-06-01',
          'Fajr': '04:00',
          'Sunrise': '05:30',
          'Dhuhr': '13:00',
          'Asr': '17:00',
          'Maghrib': '20:30',
          'Isha': '22:00',
        },
        {
          'iso': '2026-06-02',
          'Fajr': '04:00',
          'Sunrise': '05:30',
          'Dhuhr': '13:00',
          'Asr': '17:00',
          'Maghrib': '20:30',
          'Isha': '22:00',
        },
      ];

      final plan = NotificationService.cokGunlukBildirimPlaniniHesapla(
        gunler,
        konum: istanbul,
        konumSimdi: simdi,
        simdi: simdi,
        kapali: const {},
        maksGun: 2,
      );

      final yarinImsak = plan.alarmlar.where(
        (a) => a.zaman.day == 2 && a.vakitIndeksi == 0,
      );
      expect(yarinImsak, isEmpty);

      final bugunOgleHatirlatma = plan.alarmlar.firstWhere(
        (a) => a.hatirlatmaMi && a.zaman.day == 1 && a.vakitIndeksi == 2,
      );
      expect(bugunOgleHatirlatma.payload, 'vakit:2:2026-06-01');

      final yarinOgleHatirlatma = plan.alarmlar.firstWhere(
        (a) => a.hatirlatmaMi && a.zaman.day == 2 && a.vakitIndeksi == 2,
      );
      expect(yarinOgleHatirlatma.payload, 'vakit:2:2026-06-02');
      expect(plan.gunlukImza, contains(':s0'));
    });

    testWidgets('bildirimYok durumunda bildirim izni satiri gorunur ve tam_alarm_izni_acik gosterilmez', (tester) async {
      NotificationService.debugIzinDurumuGetir =
          () async => IzinDurumu.bildirimYok;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => AppDialogs.bildirimSecenekleriGoster(context),
                child: const Text('AC'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('AC'));
      await tester.pumpAndSettle();

      final sheetScrollable = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('bildirim_izni_satiri')),
        200,
        scrollable: sheetScrollable,
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('bildirim_izni_satiri')), findsOneWidget);
      expect(find.text(ceviri('tam_alarm_izni_acik')), findsNothing);
    });
  });

  test('proguard-rules guncel workmanager paketini korur', () {
    final icerik = File('android/app/proguard-rules.pro').readAsStringSync();
    expect(icerik, contains('dev.fluttercommunity.workmanager.**'));
    expect(icerik, isNot(contains('be.tramckrijte.workmanager')));
  });
}
