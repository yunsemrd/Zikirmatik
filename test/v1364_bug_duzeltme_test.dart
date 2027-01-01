import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:zikirmatik/home_screen.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_takip_servisi.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    KamuSpotuTakipServisi.debugReset();
    PrayerService.debugResetCaches();
    await StorageService.init();
    await KamuSpotuTakipServisi.init();
    LanguageManager.init('tr');
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
  });

  tearDown(() {
    KamuSpotuTakipServisi.debugReset();
    PrayerService.httpClient = http.Client();
    PrayerService.debugResetCaches();
    LanguageManager.init('tr');
  });

  test('StorageService.vakitSessizeAl komsu gun kayitlarini korur ve eskilerini temizler', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('bugun_sessiz_vakitler', ['2026-05-10:3']);

    await StorageService.vakitSessizeAl(5, gunIso: '2026-06-01');
    await StorageService.vakitSessizeAl(0, gunIso: '2026-06-02');
    await StorageService.vakitSessizeAl(4, gunIso: '2026-06-01');

    expect(StorageService.bugunSessizVakitler(gunIso: '2026-06-01'), {4, 5});
    expect(StorageService.bugunSessizVakitler(gunIso: '2026-06-02'), {0});
    expect(StorageService.bugunSessizVakitler(gunIso: '2026-05-10'), isEmpty);
  });

  test('KamuSpotuTakipServisi eszamanli yazmalarda veri kaybetmez', () async {
    await Future.wait([
      KamuSpotuTakipServisi.takipBaslat('sigara', gunlukMaliyet: 80),
      KamuSpotuTakipServisi.takipBaslat('alkol', gunlukMaliyet: 120),
    ]);

    var idler = KamuSpotuTakipServisi.aktifTakipler().map((t) => t.spotId).toSet();
    expect(idler, {'sigara', 'alkol'});

    await KamuSpotuTakipServisi.reload();
    idler = KamuSpotuTakipServisi.aktifTakipler().map((t) => t.spotId).toSet();
    expect(idler, {'sigara', 'alkol'});

    await Future.wait([
      KamuSpotuTakipServisi.kayitDegistir('sigara'),
      KamuSpotuTakipServisi.kayitDegistir('alkol'),
    ]);
    expect(KamuSpotuTakipServisi.kaydedilenler(), {'sigara', 'alkol'});

    await KamuSpotuTakipServisi.reload();
    expect(KamuSpotuTakipServisi.kaydedilenler(), {'sigara', 'alkol'});
  });

  testWidgets('Ana ekran onbellek vakit yuklemesinde sehir saat dilimiyle sorunsuz acilir ve kapanir', (tester) async {
    final tokyo = tz.getLocation('Asia/Tokyo');
    final tokyoSimdi = tz.TZDateTime.now(tokyo);
    final tokyoTarih =
        '${tokyoSimdi.year.toString().padLeft(4, '0')}-'
        '${tokyoSimdi.month.toString().padLeft(2, '0')}-'
        '${tokyoSimdi.day.toString().padLeft(2, '0')}';

    final atomik = json.encode({
      'sehir': 'TOKYO',
      'ayar': '13-1-0',
      'tarih': tokyoTarih,
      'timezone': 'Asia/Tokyo',
      'veri': {
        '_timezone': 'Asia/Tokyo',
        'iso': tokyoTarih,
        'Fajr': '04:30',
        'Sunrise': '06:00',
        'Dhuhr': '12:00',
        'Asr': '15:00',
        'Maghrib': '17:30',
        'Isha': '19:00',
      },
    });

    SharedPreferences.setMockInitialValues({
      'secili sehir': 'TOKYO',
      'cache_vakitler_atomik_v1': atomik,
    });
    StorageService.debugReset();
    await StorageService.init();

    PrayerService.httpClient = MockClient(
      (_) async => http.Response('', 500),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const MyHomePage(title: 'Zikirmatik'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(MyHomePage), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
