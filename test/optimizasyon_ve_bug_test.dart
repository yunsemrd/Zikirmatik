import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/cities.dart';
import 'package:zikirmatik/clock_service.dart';
import 'package:zikirmatik/home_screen.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_service.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_takip_servisi.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/home/dhikr_ring.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    PrayerService.debugResetCaches();
    KamuSpotuService.debugReset();
    KamuSpotuTakipServisi.debugReset();
    await StorageService.init();
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  tearDown(() {
    PrayerService.httpClient = http.Client();
    PrayerService.debugResetCaches();
    KamuSpotuService.debugReset();
    KamuSpotuTakipServisi.debugReset();
    LanguageManager.init('tr');
  });

  group('PrayerService in-flight deduplication ve önbellek izolasyonu', () {
    test(
        'fetchMonthlyPrayerTimes eşzamanlı çağrıları tek istekte birleştirir ve kopyaları izole eder',
        () async {
      PrayerService.debugSunniSimdi = DateTime(2026, 6, 15, 12);
      addTearDown(() => PrayerService.debugSunniSimdi = null);
      var istekSayisi = 0;
      final now = DateTime(2026, 6, 15, 12);
      String p(int v) => v.toString().padLeft(2, '0');
      final gunler = List.generate(10, (i) {
        final gun = now.add(Duration(days: i));
        final iso = '${gun.year}-${p(gun.month)}-${p(gun.day)}';
        return [iso, '05:45', '07:15', '12:50', '15:30', '17:55', '19:18'];
      });
      final paketBytes = gzip.encode(
        utf8.encode(
          jsonEncode({
            'yil': now.year,
            'timezone': 'Europe/Istanbul',
            'kaynak': 'Diyanet',
            'iller': {'9541': gunler},
          }),
        ),
      );

      PrayerService.httpClient = MockClient((request) async {
        istekSayisi++;
        await Future<void>.delayed(const Duration(milliseconds: 40));
        if (request.url.host.contains('github.com')) {
          return http.Response.bytes(paketBytes, 200);
        }
        return http.Response('unexpected', 404);
      });

      final sonuclar = await Future.wait([
        PrayerService.fetchMonthlyPrayerTimes('İSTANBUL'),
        PrayerService.fetchMonthlyPrayerTimes('İSTANBUL'),
        PrayerService.fetchMonthlyPrayerTimes('İSTANBUL'),
      ]);

      expect(istekSayisi, 1);
      for (final liste in sonuclar) {
        expect(liste, hasLength(10));
        expect(liste.first['imsak'], '05:45');
      }

      sonuclar.first.first['imsak'] = '99:99';
      final taze = await PrayerService.fetchMonthlyPrayerTimes('İSTANBUL');
      expect(istekSayisi, 1);
      expect(taze.first['imsak'], '05:45');

      final forceSonuclar = await Future.wait([
        PrayerService.fetchMonthlyPrayerTimes('İSTANBUL', force: true),
        PrayerService.fetchMonthlyPrayerTimes('İSTANBUL', force: true),
        PrayerService.fetchMonthlyPrayerTimes('İSTANBUL'),
      ]);
      expect(istekSayisi, 2);
      for (final liste in forceSonuclar) {
        expect(liste.first['imsak'], '05:45');
      }
    });

    test('fetchPrayerTimesByCoordinates eşzamanlı çağrıları tek istekte birleştirir',
        () async {
      var istekSayisi = 0;
      PrayerService.httpClient = MockClient((request) async {
        istekSayisi++;
        await Future<void>.delayed(const Duration(milliseconds: 40));
        return http.Response(
          jsonEncode({
            'data': {
              'timings': {
                'Fajr': '05:20 (+03)',
                'Sunrise': '06:55 (+03)',
                'Dhuhr': '12:40 (+03)',
                'Asr': '15:25 (+03)',
                'Maghrib': '17:50 (+03)',
                'Isha': '19:15 (+03)',
              },
              'meta': {'timezone': 'Europe/Istanbul'},
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final sonuclar = await Future.wait([
        PrayerService.fetchPrayerTimesByCoordinates(41.01, 28.97),
        PrayerService.fetchPrayerTimesByCoordinates(41.01, 28.97),
        PrayerService.fetchPrayerTimesByCoordinates(41.01, 28.97),
      ]);

      expect(istekSayisi, 1);
      for (final sonuc in sonuclar) {
        expect(sonuc['Fajr'], '05:20');
        expect(sonuc['_timezone'], 'Europe/Istanbul');
      }
    });

    test('Hesaplama yöntemi değişince önceki hata önbelleği yeni ayarı engellemez',
        () async {
      var istekSayisi = 0;
      PrayerService.httpClient = MockClient((request) async {
        istekSayisi++;
        if (request.url.host.contains('mtopal.dev')) {
          return http.Response('hata', 500);
        }
        final method = request.url.queryParameters['method'];
        if (method == '13') {
          return http.Response('hata', 500);
        }
        return http.Response(
          jsonEncode({
            'data': {
              'timings': {
                'Fajr': '05:33',
                'Sunrise': '07:01',
                'Dhuhr': '12:42',
                'Asr': '15:20',
                'Maghrib': '17:48',
                'Isha': '19:10',
              },
              'meta': {'timezone': 'Europe/Istanbul'},
            },
          }),
          200,
        );
      });

      await expectLater(
        PrayerService.fetchPrayerTimes('ANKARA'),
        throwsException,
      );
      final ilkIstekler = istekSayisi;
      expect(ilkIstekler, greaterThan(0));

      await StorageService.saveHesaplamaYontemi(3);
      final sonuc = await PrayerService.fetchPrayerTimes('ANKARA');
      expect(sonuc['Fajr'], '05:33');
      expect(istekSayisi, greaterThan(ilkIstekler));
    });
  });

  group('cities.dart O(1) çözümleme ve sınırlı önbellek', () {
    test('ulkeBul, ulkeAdBul ve dil bazlı ad gösterimi tutarlı çalışır', () {
      expect(ulkeBul('BERLİN')?.ad, 'ALMANYA (GERMANY)');
      expect(ulkeBul('ANKARA'), isNull);
      expect(ulkeAdBul('ALMANYA (GERMANY)')?.kita, Kita.avrupa);
      expect(ulkeAdBul(''), isNull);
      expect(ulkeAdBul(null), isNull);

      expect(sehirAdiGoster('LONDRA (LONDON)', 'tr'), 'LONDRA');
      expect(sehirAdiGoster('LONDRA (LONDON)', 'en'), 'LONDON');
      expect(sehirAdiGoster('SİNGAPUR', 'en'), 'SINGAPORE');
      expect(ulkeAdiGoster('ALMANYA (GERMANY)', 'tr'), 'ALMANYA');
      expect(ulkeAdiGoster('ALMANYA (GERMANY)', 'en'), 'GERMANY');
      expect(
        sehirAdiGoster(StorageService.varsayilanSehir, 'en'),
        dilSozlugu['en']!['varsayilan_sehir'],
      );
    });

    test('Sınırlı dinamik önbellek 512 girdi sınırını aşsa da doğru sonuç üretir', () {
      for (var i = 0; i < 620; i++) {
        final sehir = 'ÖZEL ŞEHİR $i (SPECIAL CITY $i)';
        expect(sehirAdiGoster(sehir, 'tr'), 'ÖZEL ŞEHİR $i');
        expect(sehirAdiGoster(sehir, 'en'), 'SPECIAL CITY $i');
        expect(aramaAnahtari(sehir), 'OZEL SEHIR $i (SPECIAL CITY $i)');
      }

      expect(sehirAdiGoster('ÖZEL ŞEHİR 0 (SPECIAL CITY 0)', 'tr'), 'ÖZEL ŞEHİR 0');
      expect(aramaAnahtari('ÖZEL ŞEHİR 0 (SPECIAL CITY 0)'), 'OZEL SEHIR 0 (SPECIAL CITY 0)');
    });
  });

  group('HomeScreen yaşam döngüsü sayaç flush ve sıfırlama koruması', () {
    testWidgets(
        'Uygulama paused/hidden/inactive olduğunda bekleyen sayaç zamanlayıcıyı beklemeden diske yazılır',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await StorageService.saveCity('İSTANBUL');
      PrayerService.httpClient = MockClient((_) async => http.Response('err', 500));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const MyHomePage(title: 'Test'),
        ),
      );
      await tester.pump();
      await tester.pump();

      final ring = find.byType(DhikrRing);
      expect(ring, findsOneWidget);
      await tester.ensureVisible(ring);

      await tester.tap(ring);
      await tester.pump();
      await tester.tap(ring);
      await tester.pump();
      expect(find.text('2'), findsOneWidget);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('Zikir Sayisi'), 2);
      expect(StorageService.toplamZikir(), 2);

      await tester.tap(ring);
      await tester.pump();
      expect(find.text('3'), findsOneWidget);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));

      expect(prefs.getInt('Zikir Sayisi'), 3);
      expect(StorageService.toplamZikir(), 3);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets(
        'Bekleyen sayaç varken dispose ve sıfırlama sırasında toplam sayaç kaybolmaz',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await StorageService.saveCity('İSTANBUL');
      await StorageService.saveSifirlamaOnayi(false);
      PrayerService.httpClient = MockClient((_) async => http.Response('err', 500));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const MyHomePage(title: 'Test'),
        ),
      );
      await tester.pump();
      await tester.pump();

      final ring = find.byType(DhikrRing);
      await tester.ensureVisible(ring);
      await tester.tap(ring);
      await tester.pump();
      await tester.tap(ring);
      await tester.pump();

      final sifirlaBtn = find.text(ceviri('sifirla'));
      await tester.ensureVisible(sifirlaBtn);
      await tester.tap(sifirlaBtn);
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));

      expect(find.text('0'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('Zikir Sayisi'), 0);
      expect(StorageService.toplamZikir(), 2);

      await tester.tap(ring);
      await tester.pump();
      expect(find.text('1'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));

      expect(prefs.getInt('Zikir Sayisi'), 1);
      expect(StorageService.toplamZikir(), 3);
    });
  });

  group('Servis eşzamanlı init() kilidi ve nesil koruması', () {
    test('KamuSpotuTakipServisi eşzamanlı init() ve KamuSpotuService.idIleBul/ara çalışır',
        () async {
      await Future.wait([
        KamuSpotuTakipServisi.init(),
        KamuSpotuTakipServisi.init(),
        KamuSpotuTakipServisi.init(),
      ]);
      expect(KamuSpotuTakipServisi.hazir, isTrue);

      final sigara = KamuSpotuService.idIleBul('sigara');
      expect(sigara, isNotNull);
      expect(KamuSpotuService.ara('sigara'), contains(sigara));
      expect(KamuSpotuService.idIleBul('yok'), isNull);
    });
  });

  group('ClockService ve StorageService düzeltmeleri', () {
    test('ClockService ilk dinleyicide zamanı tazeler ve yaşam döngüsüne tepki verir', () {
      void dinle() {}
      ClockService.instance.simdi.addListener(dinle);
      final fark = DateTime.now().difference(ClockService.instance.simdi.value).abs();
      expect(fark.inSeconds, lessThan(5));

      ClockService.instance.didChangeAppLifecycleState(AppLifecycleState.hidden);
      ClockService.instance.didChangeAppLifecycleState(AppLifecycleState.detached);
      ClockService.instance.didChangeAppLifecycleState(AppLifecycleState.resumed);
      ClockService.instance.simdi.removeListener(dinle);
    });
  });
}
