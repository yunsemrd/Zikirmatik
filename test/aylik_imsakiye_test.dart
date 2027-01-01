import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/ramazan_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';

String _ikiHane(int v) => v.toString().padLeft(2, '0');

String _dmy(DateTime dt) =>
    '${_ikiHane(dt.day)}.${_ikiHane(dt.month)}.${dt.year}';

String _iso(DateTime dt) =>
    '${dt.year}-${_ikiHane(dt.month)}-${_ikiHane(dt.day)}';

List<Map<String, dynamic>> _sahteImsakiyem30Gun(DateTime baslangic) {
  return List.generate(30, (i) {
    final gun = baslangic.add(Duration(days: i));
    final dk = _ikiHane(10 + (i % 45));
    return {
      'date': '${_iso(gun)}T00:00:00.000Z',
      'times': {
        'imsak': '06:$dk',
        'gunes': '07:$dk',
        'ogle': '12:$dk',
        'ikindi': '15:$dk',
        'aksam': '17:$dk',
        'yatsi': '19:$dk',
      },
    };
  });
}

List<Map<String, dynamic>> _sahteDiyanet30Gun(DateTime baslangic) {
  return List.generate(30, (i) {
    final gun = baslangic.add(Duration(days: i));
    final dk = _ikiHane(10 + (i % 45));
    return {
      'Imsak': '06:$dk',
      'Gunes': '07:$dk',
      'Ogle': '12:$dk',
      'Ikindi': '15:$dk',
      'Aksam': '17:$dk',
      'Yatsi': '19:$dk',
      'MiladiTarihKisa': _dmy(gun),
      'MiladiTarihKisaIso8601': '${_iso(gun)}T00:00:00',
    };
  });
}

List<Map<String, String>> _sahteAylikListe(DateTime bugun) {
  return List.generate(30, (i) {
    final gun = bugun.add(Duration(days: i));
    final dk = _ikiHane(10 + (i % 40));
    return {
      'tarih': _dmy(gun),
      'iso': _iso(gun),
      'imsak': '06:$dk',
      'gunes': '07:$dk',
      'ogle': '12:$dk',
      'ikindi': '15:$dk',
      'aksam': '17:$dk',
      'yatsi': '19:$dk',
    };
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    StorageService.debugReset();
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    PrayerService.debugResetCaches();
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  tearDown(() {
    PrayerService.httpClient = http.Client();
    PrayerService.debugResetCaches();
    LanguageManager.init('tr');
  });

  group('PrayerService 30 günlük önbellek ve aylık imsakiye', () {
    test('Yıllık/çok günlük İmsakiyem yanıtını normalize ederek önbellekler',
        () async {
      var istekSayisi = 0;
      final bugun = PrayerService.turkiyeSimdi();
      final sahte = _sahteImsakiyem30Gun(bugun);

      PrayerService.httpClient = MockClient((request) async {
        if (request.url.host.contains('imsakiyem.com')) {
          istekSayisi++;
          return http.Response(
            jsonEncode({
              'success': true,
              'code': 200,
              'data': sahte,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('not found', 404);
      });

      final liste = await PrayerService.fetchMonthlyPrayerTimes('İSTANBUL');
      expect(liste.length, 30);
      expect(istekSayisi, 1);
      expect(liste.first['tarih'], _dmy(bugun));
      expect(liste.first['iso'], _iso(bugun));
      expect(liste.first['imsak'], '06:10');
      expect(liste.first['gunes'], '07:10');
      expect(liste.first['ogle'], '12:10');
      expect(liste.first['ikindi'], '15:10');
      expect(liste.first['aksam'], '17:10');
      expect(liste.first['yatsi'], '19:10');

      final ikinci = await PrayerService.fetchMonthlyPrayerTimes('İSTANBUL');
      expect(ikinci.length, 30);
      expect(istekSayisi, 1);

      final zorla =
          await PrayerService.fetchMonthlyPrayerTimes('İSTANBUL', force: true);
      expect(zorla.length, 30);
      expect(istekSayisi, 2);
    });

    test(
        'Ertesi gün çevrimdışı kalındığında 30 günlük önbellekten yeni günün vakitleri döner',
        () async {
      final bugun = PrayerService.turkiyeSimdi();
      final dun = bugun.subtract(const Duration(days: 1));
      final sahte30Gun = _sahteDiyanet30Gun(dun);

      final normalizeAylik = sahte30Gun
          .asMap()
          .entries
          .map((e) {
            final gun = dun.add(Duration(days: e.key));
            return {
              'tarih': _dmy(gun),
              'iso': _iso(gun),
              'imsak': e.value['Imsak'].toString(),
              'gunes': e.value['Gunes'].toString(),
              'ogle': e.value['Ogle'].toString(),
              'ikindi': e.value['Ikindi'].toString(),
              'aksam': e.value['Aksam'].toString(),
              'yatsi': e.value['Yatsi'].toString(),
            };
          })
          .toList();

      SharedPreferences.setMockInitialValues({
        'cache_vakitler_sehir': 'DUZCE',
        'cache_vakitler_tarih': _iso(dun),
        'cache_vakitler_ayar': '13-1-0',
        'cache_vakitler_json': jsonEncode({
          'Fajr': '06:10',
          'Sunrise': '07:10',
          'Dhuhr': '12:10',
          'Asr': '15:10',
          'Maghrib': '17:10',
          'Isha': '19:10',
          '_timezone': 'Europe/Istanbul',
        }),
        'cache_aylik_vakitler_sehir': 'DUZCE',
        'cache_aylik_vakitler_ayar': '13-1-0',
        'cache_aylik_vakitler_json': jsonEncode(normalizeAylik),
      });
      PrayerService.debugResetCaches();

      PrayerService.httpClient =
          MockClient((_) async => http.Response('hata', 500));

      final bugununVakitleri = await PrayerService.fetchPrayerTimes('DÜZCE');
      expect(bugununVakitleri['Fajr'], '06:11');
      expect(bugununVakitleri['imsak'], '06:11');
      expect(bugununVakitleri['Sunrise'], '07:11');
      expect(bugununVakitleri['Dhuhr'], '12:11');
      expect(bugununVakitleri['Asr'], '15:11');
      expect(bugununVakitleri['Maghrib'], '17:11');
      expect(bugununVakitleri['Isha'], '19:11');
      expect(bugununVakitleri['_timezone'], 'Europe/Istanbul');
    });

    test(
        'Uluslararası şehirde Aladhan calendarByCity kullanılır, ağ hatasında tek günlük önbellek 1 elemanlı döner',
        () async {
      final bugun = DateTime(2026, 6, 15, 12);
      PrayerService.debugSunniSimdi = bugun;
      addTearDown(() => PrayerService.debugSunniSimdi = null);
      PrayerService.httpClient = MockClient((request) async {
        if (request.url.path.contains('/v1/calendarByCity/')) {
          return http.Response(
            jsonEncode({
              'code': 200,
              'status': 'OK',
              'data': [
                {
                  'timings': {
                    'Fajr': '05:11 (GMT)',
                    'Sunrise': '06:59 (GMT)',
                    'Dhuhr': '11:49 (GMT)',
                    'Asr': '14:02 (GMT)',
                    'Maghrib': '16:28 (GMT)',
                    'Isha': '18:10 (GMT)',
                  },
                  'date': {
                    'gregorian': {
                      'date':
                          '${_ikiHane(bugun.day)}-${_ikiHane(bugun.month)}-${bugun.year}',
                    },
                  },
                  'meta': {'timezone': 'Europe/London'},
                }
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('hata', 500);
      });

      final londonList =
          await PrayerService.fetchMonthlyPrayerTimes('LONDRA (LONDON)');
      expect(londonList.length, 1);
      expect(londonList.first['imsak'], '05:11');
      expect(londonList.first['iso'], _iso(bugun));

      SharedPreferences.setMockInitialValues({
        'cache_vakitler_sehir': 'PARIS',
        'cache_vakitler_tarih': _iso(bugun),
        'cache_vakitler_ayar': '13-1-0',
        'cache_vakitler_json': jsonEncode({
          'Fajr': '05:30',
          'Sunrise': '07:15',
          'Dhuhr': '12:40',
          'Asr': '14:55',
          'Maghrib': '17:10',
          'Isha': '18:45',
        }),
      });
      PrayerService.debugResetCaches();
      PrayerService.debugSunniSimdi = bugun;
      PrayerService.httpClient =
          MockClient((_) async => http.Response('hata', 500));

      final parisFallback = await PrayerService.fetchMonthlyPrayerTimes('PARIS');
      expect(parisFallback.length, 1);
      expect(parisFallback.first['imsak'], '05:30');
      expect(parisFallback.first['yatsi'], '18:45');
    });
  });

  group('AylikImsakiyePage widget testleri', () {
    Widget sarici(Widget child) {
      return MaterialApp(
        theme: AppTheme.dark,
        home: child,
      );
    }

    testWidgets('30 günlük tabloyu çizer ve bugünün satırını vurgular',
        (tester) async {
      final bugun = PrayerService.turkiyeSimdi();
      final liste = _sahteAylikListe(bugun);

      await tester.pumpWidget(
        sarici(
          RamazanPage(
            sehir: 'İSTANBUL',
            veriYukleyici: (_) async => liste,
            baslangicSekme: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aylık İmsakiye'), findsOneWidget);
      expect(find.text('İSTANBUL'), findsOneWidget);
      expect(find.text('Tarih'), findsOneWidget);
      expect(find.text('İmsak'), findsOneWidget);
      expect(find.text('Güneş'), findsOneWidget);
      expect(find.text('Öğle'), findsOneWidget);
      expect(find.text('İkindi'), findsOneWidget);
      expect(find.text('Akşam'), findsOneWidget);
      expect(find.text('Yatsı'), findsOneWidget);

      final bugunSatiri = find.byKey(const Key('imsakiye_bugun_satiri'));
      expect(bugunSatiri, findsOneWidget);
      expect(find.descendant(of: bugunSatiri, matching: find.text('Bugün')),
          findsOneWidget);
      expect(find.text(_dmy(bugun)), findsOneWidget);

      final container = tester.widget<Container>(
        find
            .descendant(
              of: bugunSatiri,
              matching: find.byType(Container),
            )
            .first,
      );
      final dekor = container.decoration! as BoxDecoration;
      expect(dekor.border?.top.color, AppColors.gold);
      expect(dekor.color, AppColors.gold.withAlpha(24));
    });

    testWidgets('İngilizce ve Arapça başlık ile bugün rozetini gösterir',
        (tester) async {
      final bugun = DateTime.now();
      final liste = _sahteAylikListe(bugun);

      LanguageManager.init('en');
      await tester.pumpWidget(
        sarici(
          RamazanPage(
            sehir: 'LONDRA (LONDON)',
            veriYukleyici: (_) async => liste,
            baslangicSekme: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Monthly Prayer Timetable'), findsOneWidget);
      expect(find.text('LONDON'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);

      LanguageManager.init('ar');
      await tester.pumpWidget(
        sarici(
          RamazanPage(
            sehir: 'MEKKE (MECCA)',
            veriYukleyici: (_) async => liste,
            baslangicSekme: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إمساكية الشهر'), findsOneWidget);
      expect(find.text('اليوم'), findsOneWidget);
    });

    testWidgets('Yenileme ve hata/tekrar dene akışını doğru yönetir',
        (tester) async {
      final bugun = PrayerService.turkiyeSimdi();
      var deneme = 0;

      await tester.pumpWidget(
        sarici(
          RamazanPage(
            sehir: 'ANKARA',
            baslangicSekme: 1,
            veriYukleyici: (_) async {
              deneme++;
              if (deneme == 1) {
                throw Exception('Bağlantı yok');
              }
              return _sahteAylikListe(bugun);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tekrar Dene'), findsOneWidget);

      await tester.tap(find.text('Tekrar Dene'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('imsakiye_bugun_satiri')), findsOneWidget);
      expect(deneme, 2);

      await tester.tap(find.byKey(const Key('imsakiye_yenile_buton')));
      await tester.pumpAndSettle();
      expect(deneme, 3);
    });

    testWidgets('360x640 dar ekranda taşma olmadan çizilir', (tester) async {
      final bugun = PrayerService.turkiyeSimdi();
      final liste = _sahteAylikListe(bugun);

      final hatalar = <FlutterErrorDetails>[];
      final eskiHataIsleyici = FlutterError.onError;
      FlutterError.onError = (details) {
        hatalar.add(details);
      };

      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;

      try {
        await tester.pumpWidget(
          sarici(
            RamazanPage(
              sehir: 'KAHRAMANMARAŞ',
              veriYukleyici: (_) async => liste,
              baslangicSekme: 1,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('imsakiye_bugun_satiri')), findsOneWidget);
        expect(hatalar, isEmpty);
      } finally {
        FlutterError.onError = eskiHataIsleyici;
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      }
    });

    testWidgets(
        'Bugünün tarihi 20. indeksteyken açılışta otomatik kaydırma ile ekranda görünür',
        (tester) async {
      final bugun = PrayerService.turkiyeSimdi();
      final baslangic = bugun.subtract(const Duration(days: 20));
      final liste = _sahteAylikListe(baslangic);

      await tester.pumpWidget(
        sarici(
          RamazanPage(
            sehir: 'İSTANBUL',
            veriYukleyici: (_) async => liste,
            baslangicSekme: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final bugunSatiri = find.byKey(const Key('imsakiye_bugun_satiri'));
      expect(bugunSatiri, findsOneWidget);

      final listViewFinder = find.byType(ListView);
      final listView = tester.widget<ListView>(listViewFinder);
      expect(listView.controller?.offset, greaterThan(0));

      final listRect = tester.getRect(listViewFinder);
      final bugunRect = tester.getRect(bugunSatiri);
      expect(bugunRect.top, greaterThanOrEqualTo(listRect.top));
      expect(bugunRect.bottom, lessThanOrEqualTo(listRect.bottom));
    });

    testWidgets('Ramazan ve Aylık İmsakiye sekmeleri arasında geçiş çalışır',
        (tester) async {
      final bugun = PrayerService.turkiyeSimdi();
      final liste = _sahteAylikListe(bugun);

      await tester.pumpWidget(
        sarici(
          RamazanPage(
            vakitler: const {'Fajr': '05:10', 'Maghrib': '19:45'},
            sehir: 'İSTANBUL',
            veriYukleyici: (_) async => liste,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Sahur'), findsOneWidget);
      expect(find.byKey(const Key('imsakiye_bugun_satiri')), findsNothing);

      await tester.tap(find.byKey(const Key('ramazan_sekme_imsakiye')));
      await tester.pumpAndSettle();

      expect(find.text('Sahur'), findsNothing);
      expect(find.byKey(const Key('imsakiye_bugun_satiri')), findsOneWidget);

      await tester.tap(find.byKey(const Key('ramazan_sekme_ramazan')));
      await tester.pump();

      expect(find.text('Sahur'), findsOneWidget);
    });
  });
}
