import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pdfx/pdfx.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/quran_page.dart';
import 'package:zikirmatik/ramazan_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/home/home_header.dart';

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
    await StorageService.init();
    LanguageManager.init('tr');
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
  });

  tearDown(() {
    PrayerService.httpClient = http.Client();
    PrayerService.debugResetCaches();
    QuranPage.debugPdfDestekKontrolu = hasPdfSupport;
    LanguageManager.init('tr');
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
  });

  testWidgets('QuranPage cekmece kapat butonu sayfayi pop etmeden sadece cekmeceyi kapatir', (tester) async {
    QuranPage.debugPdfDestekKontrolu = () async => false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => QuranPage.dilIcin('tr'),
                ),
              ),
              child: const Text('ANA_SAYFA'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('ANA_SAYFA'));
    await tester.pumpAndSettle();
    expect(find.byType(QuranPage), findsOneWidget);

    await tester.tap(find.byIcon(Icons.format_list_bulleted_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(Drawer), findsOneWidget);

    final kapatButon = find.descendant(
      of: find.byType(Drawer),
      matching: find.byIcon(Icons.close_rounded),
    );
    expect(kapatButon, findsOneWidget);
    await tester.tap(kapatButon);
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsNothing);
    expect(find.byType(QuranPage), findsOneWidget);
    expect(find.text('ANA_SAYFA'), findsNothing);
  });

  testWidgets('HomeHeader verilen referansTarih takvim gununu gosterir', (tester) async {
    final hedefTarih = DateTime(2030, 5, 17, 23, 45);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: HomeHeader(
            sehir: 'TOKYO',
            referansTarih: hedefTarih,
            onMenu: () {},
            onCityTap: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('2030'), findsOneWidget);
  });

  testWidgets('RamazanPage bos vakitlerle acildiginda disk onbellegini kullanir ve farkli saat diliminde bugun orucu isaretler', (tester) async {
    tz.setLocalLocation(tz.getLocation('America/New_York'));
    final tokyo = tz.getLocation('Asia/Tokyo');
    final tokyoSimdi = tz.TZDateTime.now(tokyo);
    final tokyoIso =
        '${tokyoSimdi.year.toString().padLeft(4, '0')}-'
        '${tokyoSimdi.month.toString().padLeft(2, '0')}-'
        '${tokyoSimdi.day.toString().padLeft(2, '0')}';

    final atomik = json.encode({
      'sehir': 'TOKYO',
      'ayar': '13-1-0',
      'tarih': tokyoIso,
      'timezone': 'Asia/Tokyo',
      'veri': {
        '_timezone': 'Asia/Tokyo',
        'iso': tokyoIso,
        'Fajr': '04:12',
        'Sunrise': '05:40',
        'Dhuhr': '11:55',
        'Asr': '15:20',
        'Maghrib': '18:45',
        'Isha': '20:10',
      },
    });

    SharedPreferences.setMockInitialValues({
      'secili sehir': 'TOKYO',
      'cache_vakitler_atomik_v1': atomik,
    });
    StorageService.debugReset();
    await StorageService.init();
    await StorageService.saveResmiHicri(
      iso: tokyoIso,
      gun: 1,
      ay: 9,
      yil: 1447,
      sehir: 'TOKYO',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const RamazanPage(sehir: 'TOKYO'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('04:12'), findsOneWidget);
    expect(find.text('18:45'), findsOneWidget);

    final orucButon = find.text(ceviri('bugun_oruc'));
    await tester.scrollUntilVisible(
      orucButon,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(orucButon);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(StorageService.orucGunleriSync(), contains(tokyoIso));
  });

  test('PrayerService A -> B -> A sehir gecisinde ucan eski nesil yuzunden aktif sehrin onbellegini dusurmez', () async {
    final ilkYanit = Completer<http.Response>();
    final ikinciYanit = Completer<http.Response>();
    var koordinatCagri = 0;

    PrayerService.httpClient = MockClient((istek) {
      if (istek.url.toString().contains('latitude=41.01')) {
        koordinatCagri++;
        return koordinatCagri == 1 ? ilkYanit.future : ikinciYanit.future;
      }
      return Future.value(http.Response('', 500));
    });

    final ucusA1 = PrayerService.fetchPrayerTimes('41.01, 28.97');
    await Future<void>.delayed(Duration.zero);

    try {
      await PrayerService.fetchPrayerTimes('ANKARA');
    } catch (_) {}

    final ucusA2 = PrayerService.fetchPrayerTimes('41.01, 28.97');
    await Future<void>.delayed(Duration.zero);
    expect(identical(ucusA1, ucusA2), isFalse);

    final bugun = DateTime.now();
    final gTarih =
        '${bugun.day.toString().padLeft(2, '0')}-'
        '${bugun.month.toString().padLeft(2, '0')}-'
        '${bugun.year.toString().padLeft(4, '0')}';
    final govde = json.encode({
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
          'readable': 'Today',
          'gregorian': {'date': gTarih},
          'hijri': {'day': '14', 'month': {'number': 9}, 'year': '1448'},
        },
        'meta': {'timezone': 'Europe/Istanbul'},
      },
    });

    ilkYanit.complete(http.Response(govde, 200));
    ikinciYanit.complete(http.Response(govde, 200));
    await ucusA1;
    await ucusA2;

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('cache_vakitler_atomik_v1'), isNotNull);
    expect(StorageService.resmiHicri()?.gun, 14);
    expect(StorageService.resmiHicri()?.ay, 9);
  });
}
