import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/cities.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/qibla_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
    await StorageService.init();
  });

  tearDown(() {
    StorageService.debugReset();
    LanguageManager.init('tr');
  });

  group('Kıble saf matematik yardımcıları', () {
    test('kibleAcisiHesapla İstanbul, Ankara ve Londra için doğru açı üretir',
        () {
      final istanbul = kibleAcisiHesapla(41.0082, 28.9784);
      final ankara = kibleAcisiHesapla(39.9334, 32.8597);
      final londra = kibleAcisiHesapla(51.5074, -0.1278);

      expect(istanbul, inInclusiveRange(150.5, 152.5));
      expect(ankara, inInclusiveRange(159.0, 161.5));
      expect(londra, inInclusiveRange(118.0, 120.5));

      for (final aci in [istanbul, ankara, londra]) {
        expect(aci, greaterThanOrEqualTo(0.0));
        expect(aci, lessThan(360.0));
      }
    });

    test('kabeMesafesiKmHesapla Haversine mesafesini km cinsinden hesaplar', () {
      expect(kabeMesafesiKmHesapla(21.4225, 39.8262), closeTo(0.0, 0.01));

      final istanbulKm = kabeMesafesiKmHesapla(41.0082, 28.9784);
      final ankaraKm = kabeMesafesiKmHesapla(39.9334, 32.8597);
      final londraKm = kabeMesafesiKmHesapla(51.5074, -0.1278);

      expect(istanbulKm, inInclusiveRange(2380.0, 2425.0));
      expect(ankaraKm, inInclusiveRange(2140.0, 2175.0));
      expect(londraKm, inInclusiveRange(4770.0, 4820.0));
    });

    test('sehirKoordinatiBul 81 il ve tüm dünya şehirlerini çözer', () {
      for (final il in turkiyeSehirleri) {
        final sonuc = sehirKoordinatiBul(il);
        expect(sonuc, isNotNull, reason: '$il bulunamadı');
        expect(sonuc!.lat, inInclusiveRange(35.0, 43.0), reason: il);
        expect(sonuc.lon, inInclusiveRange(25.0, 45.0), reason: il);
      }

      for (final sehir in dunyaSehirleri) {
        final sonuc = sehirKoordinatiBul(sehir);
        expect(sonuc, isNotNull, reason: '$sehir bulunamadı');
        expect(sonuc!.lat, inInclusiveRange(-90.0, 90.0), reason: sehir);
        expect(sonuc.lon, inInclusiveRange(-180.0, 180.0), reason: sehir);
      }
    });

    test(
        'sehirKoordinatiBul Türkçe karakter, büyük/küçük harf ve parantezleri normalize eder',
        () {
      expect(sehirKoordinatiBul('istanbul'), sehirKoordinatiBul('İSTANBUL'));
      expect(sehirKoordinatiBul('İstanbul'), sehirKoordinatiBul('ISTANBUL'));
      expect(sehirKoordinatiBul('sanliurfa'), sehirKoordinatiBul('ŞANLIURFA'));
      expect(sehirKoordinatiBul('düzce'), sehirKoordinatiBul('DÜZCE'));
      expect(
        sehirKoordinatiBul('LONDRA (LONDON)'),
        sehirKoordinatiBul('LONDON'),
      );
      expect(
        sehirKoordinatiBul('LONDRA'),
        sehirKoordinatiBul('LONDON'),
      );
      expect(
        sehirKoordinatiBul('MÜNİH (MUNICH)'),
        sehirKoordinatiBul('MUNICH'),
      );
      expect(sehirKoordinatiBul(''), isNull);
      expect(sehirKoordinatiBul('BILINMEYEN_SEHIR_XYZ'), isNull);
    });

    test('sehirKoordinatiBul koordinat metnini çözer ve geçersizleri reddeder',
        () {
      expect(
        sehirKoordinatiBul('51.9244, 4.4777'),
        (lat: 51.9244, lon: 4.4777),
      );
      expect(
        sehirKoordinatiBul(' -6.2088 , 106.8456 '),
        (lat: -6.2088, lon: 106.8456),
      );
      expect(sehirKoordinatiBul('95.0, 4.4777'), isNull);
      expect(sehirKoordinatiBul('51.9244, 181.0'), isNull);
      expect(sehirKoordinatiBul('NaN, 4.4777'), isNull);
      expect(sehirKoordinatiBul('abc, def'), isNull);
      expect(sehirKoordinatiBul('1, 2, 3'), isNull);
    });

    test('kisaAciFarki 0/360 sınırında en kısa işaretli farkı döndürür', () {
      expect(kisaAciFarki(0.1, 359.8), closeTo(0.3, 1e-9));
      expect(kisaAciFarki(359.8, 0.1), closeTo(-0.3, 1e-9));
      expect(kisaAciFarki(180.0, 0.0), closeTo(180.0, 1e-9));
      expect(kisaAciFarki(270.0, 90.0), closeTo(180.0, 1e-9));
      expect(kisaAciFarki(90.0, 270.0), closeTo(180.0, 1e-9));
    });
  });

  group('QiblaPage widget testleri', () {
    testWidgets(
      'GPS konumu ile kıble açısı ve Kâbe mesafesini (LTR km) gösterir',
      (tester) async {
        final beklenenAci = kibleAcisiHesapla(41.0082, 28.9784);
        final beklenenKm = kabeMesafesiKmHesapla(41.0082, 28.9784).round();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: QiblaPage(
              sensorleriBaslat: false,
              konumSaglayici: () async => (
                lat: 41.0082,
                lon: 28.9784,
                sehirYedegi: false,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('${beklenenAci.toStringAsFixed(1)}°'),
          findsOneWidget,
        );

        final mesafeFinder = find.byKey(const Key('kible_kabe_mesafe_deger'));
        expect(mesafeFinder, findsOneWidget);
        final mesafeText = tester.widget<Text>(mesafeFinder);
        expect(mesafeText.data, '$beklenenKm km');
        expect(mesafeText.textDirection, TextDirection.ltr);

        expect(
          find.byKey(const Key('kible_sehir_kaynak_rozeti')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'şehir yedeği aktifken kayıtlı şehir rozeti ve mesafeyi gösterir',
      (tester) async {
        await StorageService.saveCity('ANKARA');
        final ankara = sehirKoordinatiBul('ANKARA')!;
        final beklenenKm =
            kabeMesafesiKmHesapla(ankara.lat, ankara.lon).round();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: QiblaPage(
              sensorleriBaslat: false,
              konumSaglayici: () async => (
                lat: ankara.lat,
                lon: ankara.lon,
                sehirYedegi: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('kible_sehir_kaynak_rozeti')),
          findsOneWidget,
        );
        expect(find.text('Şehir merkezine göre: ANKARA'), findsOneWidget);

        final mesafeText = tester.widget<Text>(
          find.byKey(const Key('kible_kabe_mesafe_deger')),
        );
        expect(mesafeText.data, '$beklenenKm km');
      },
    );

    testWidgets(
      'hata ekranında Seçili Şehre Göre Göster butonu şehir yedeğine geçirir',
      (tester) async {
        await StorageService.saveCity('İZMİR');
        final izmir = sehirKoordinatiBul('İZMİR')!;
        final beklenenKm =
            kabeMesafesiKmHesapla(izmir.lat, izmir.lon).round();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: QiblaPage(
              sensorleriBaslat: false,
              konumSaglayici: () async => throw Exception('GPS kapalı'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final yedekButon = find.byKey(const Key('kible_sehir_yedek_buton'));
        expect(yedekButon, findsOneWidget);
        expect(find.textContaining('Exception'), findsNothing);
        expect(find.textContaining('GPS kapalı'), findsNothing);

        await tester.tap(yedekButon);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('kible_sehir_kaynak_rozeti')),
          findsOneWidget,
        );
        expect(find.text('Şehir merkezine göre: İZMİR'), findsOneWidget);
        expect(
          tester
              .widget<Text>(find.byKey(const Key('kible_kabe_mesafe_deger')))
              .data,
          '$beklenenKm km',
        );
      },
    );

    testWidgets(
      'özel şehir için GPS yoksa önbellekteki _lat/_lon koordinatlarını kullanır',
      (tester) async {
        final oncekiClient = PrayerService.httpClient;
        PrayerService.debugResetCaches();
        PrayerService.httpClient = MockClient((_) async {
          return http.Response(
            jsonEncode({
              'data': {
                'timings': {
                  'Fajr': '05:10',
                  'Sunrise': '06:55',
                  'Dhuhr': '13:30',
                  'Asr': '17:15',
                  'Maghrib': '20:10',
                  'Isha': '21:55',
                },
                'meta': {
                  'timezone': 'Europe/Amsterdam',
                  'latitude': 51.9244,
                  'longitude': 4.4777,
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });
        addTearDown(() {
          PrayerService.httpClient = oncekiClient;
          PrayerService.debugResetCaches();
        });

        await StorageService.saveCity('ROTTERDAM');
        await PrayerService.fetchPrayerTimes('ROTTERDAM');
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cache_vakitler_tarih', '2020-01-01');

        final beklenenAci = kibleAcisiHesapla(51.9244, 4.4777);
        final beklenenKm = kabeMesafesiKmHesapla(51.9244, 4.4777).round();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: QiblaPage(
              sensorleriBaslat: false,
              konumSaglayici: () async => throw Exception('GPS kapalı'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('kible_sehir_yedek_buton')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('kible_sehir_kaynak_rozeti')),
          findsOneWidget,
        );
        expect(find.text('Şehir merkezine göre: ROTTERDAM'), findsOneWidget);
        expect(find.text('Şehir merkezine göre: İSTANBUL'), findsNothing);
        expect(
          find.text('${beklenenAci.toStringAsFixed(1)}°'),
          findsOneWidget,
        );
        expect(
          tester
              .widget<Text>(find.byKey(const Key('kible_kabe_mesafe_deger')))
              .data,
          '$beklenenKm km',
        );
      },
    );

    testWidgets('360x640 dar ekranda pusula ve hata görünümü taşmaz',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final duzce = sehirKoordinatiBul('DÜZCE')!;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: QiblaPage(
            sensorleriBaslat: false,
            konumSaglayici: () async => (
              lat: duzce.lat,
              lon: duzce.lon,
              sehirYedegi: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const Key('kible_sehir_kaynak_rozeti')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('kible_kabe_mesafe_deger')),
        findsOneWidget,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: QiblaPage(
            key: const ValueKey('hata_360'),
            sensorleriBaslat: false,
            konumSaglayici: () async => throw Exception('Konum alınamadı'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('kible_sehir_yedek_buton')), findsOneWidget);
    });

    testWidgets(
      'İngilizce ve Arapça dillerinde buton, şehir rozeti ve Kâbe mesafe başlığını yerelleştirir',
      (tester) async {
        LanguageManager.init('en');
        await StorageService.saveCity('LONDRA (LONDON)');

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: QiblaPage(
              sensorleriBaslat: false,
              konumSaglayici: () async => throw Exception('GPS off'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Show by Selected City'), findsOneWidget);

        await tester.tap(find.byKey(const Key('kible_sehir_yedek_buton')));
        await tester.pumpAndSettle();

        expect(find.text('Based on city center: LONDON'), findsOneWidget);
        expect(find.text('Distance to Kaaba'), findsOneWidget);

        LanguageManager.activeLanguage.value = 'ar';
        await tester.pump();

        expect(find.text('حسب مركز المدينة: LONDON'), findsOneWidget);
        expect(find.text('المسافة إلى الكعبة'), findsOneWidget);
      },
    );

    testWidgets(
      '360x640 ve 1.3x yazı ölçeğinde pusula, hata görünümü ve RTL Arapça taşmaz',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await StorageService.saveCity('ŞANLIURFA');
        final sanliurfa = sehirKoordinatiBul('ŞANLIURFA')!;

        Widget cerceve(Widget icerik) {
          return MaterialApp(
            theme: AppTheme.dark,
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.3),
                ),
                child: child!,
              );
            },
            home: icerik,
          );
        }

        await tester.pumpWidget(
          cerceve(
            QiblaPage(
              key: const ValueKey('dar_13x_tr'),
              sensorleriBaslat: false,
              konumSaglayici: () async => (
                lat: sanliurfa.lat,
                lon: sanliurfa.lon,
                sehirYedegi: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const Key('kible_sehir_kaynak_rozeti')),
          findsOneWidget,
        );

        LanguageManager.activeLanguage.value = 'ar';
        await tester.pumpAndSettle();

        expect(metinYonu, TextDirection.rtl);
        expect(tester.takeException(), isNull);
        final mesafeText = tester.widget<Text>(
          find.byKey(const Key('kible_kabe_mesafe_deger')),
        );
        expect(mesafeText.textDirection, TextDirection.ltr);

        await tester.pumpWidget(
          cerceve(
            QiblaPage(
              key: const ValueKey('dar_13x_ar_hata'),
              sensorleriBaslat: false,
              konumSaglayici: () async => throw Exception('GPS off'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('kible_sehir_yedek_buton')), findsOneWidget);
        expect(find.text('عرض حسب المدينة المختارة'), findsOneWidget);
      },
    );

    testWidgets(
      'pusula dönüşünde RepaintBoundary/Transform ile tam sayfa yeniden kurulmaz',
      (tester) async {
        const methodChannel =
            MethodChannel('dev.fluttercommunity.plus/sensors/method');
        const accelChannel =
            MethodChannel('dev.fluttercommunity.plus/sensors/accelerometer');
        const magChannel =
            MethodChannel('dev.fluttercommunity.plus/sensors/magnetometer');

        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(methodChannel, (_) async => null);
        messenger.setMockMethodCallHandler(accelChannel, (_) async => null);
        messenger.setMockMethodCallHandler(magChannel, (_) async => null);
        addTearDown(() {
          messenger.setMockMethodCallHandler(methodChannel, null);
          messenger.setMockMethodCallHandler(accelChannel, null);
          messenger.setMockMethodCallHandler(magChannel, null);
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: QiblaPage(
              sensorleriBaslat: true,
              konumSaglayici: () async => (
                lat: 41.0082,
                lon: 28.9784,
                sehirYedegi: false,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        Future<void> sensorGonder(String kanal, double x, double y, double z) {
          final veri = const StandardMethodCodec().encodeSuccessEnvelope(
            <double>[x, y, z, 1000000.0],
          );
          return messenger.handlePlatformMessage(kanal, veri, (_) {});
        }

        await sensorGonder(accelChannel.name, 0.0, 0.0, 9.81);
        await sensorGonder(magChannel.name, 0.0, 40.0, 0.0);
        await tester.pumpAndSettle();

        final scaffoldIlk = tester.widget<Scaffold>(find.byType(Scaffold));
        final appBarIlk = tester.widget<AppBar>(find.byType(AppBar));
        final donenIbreFinder = find.descendant(
          of: find.byType(QiblaPage),
          matching: find.byWidgetPredicate(
            (w) => w is Transform && w.child is RepaintBoundary,
          ),
        );
        expect(donenIbreFinder, findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(QiblaPage),
            matching: find.byType(RepaintBoundary),
          ),
          findsAtLeastNWidgets(4),
        );

        final matrisIlk = tester.widget<Transform>(donenIbreFinder).transform;

        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await sensorGonder(magChannel.name, 30.0, 20.0, 0.0);
        await tester.pumpAndSettle();

        final scaffoldSonra = tester.widget<Scaffold>(find.byType(Scaffold));
        final appBarSonra = tester.widget<AppBar>(find.byType(AppBar));
        final matrisSonra = tester.widget<Transform>(donenIbreFinder).transform;

        expect(identical(scaffoldIlk, scaffoldSonra), isTrue);
        expect(identical(appBarIlk, appBarSonra), isTrue);
        expect(matrisSonra, isNot(equals(matrisIlk)));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'konumSaglayici tamamlanmadan sayfa kapatılırsa dispose sonrası setState hatası vermez',
      (tester) async {
        for (final hataDurumu in [false, true]) {
          final completer =
              Completer<({double lat, double lon, bool sehirYedegi})>();

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.dark,
              home: Builder(
                builder: (context) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => QiblaPage(
                            sensorleriBaslat: false,
                            konumSaglayici: () => completer.future,
                          ),
                        ),
                      );
                    },
                    child: const Text('git'),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('git'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));

          expect(find.byType(QiblaPage), findsOneWidget);

          await tester.pageBack();
          await tester.pumpAndSettle();

          expect(find.byType(QiblaPage), findsNothing);

          if (hataDurumu) {
            completer.completeError(Exception('GPS hatası'));
          } else {
            completer.complete((
              lat: 41.0082,
              lon: 28.9784,
              sehirYedegi: false,
            ));
          }
          await tester.pump();

          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
