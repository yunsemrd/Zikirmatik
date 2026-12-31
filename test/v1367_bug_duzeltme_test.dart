import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:zikirmatik/home_screen.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/notification_service.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/qibla_page.dart';
import 'package:zikirmatik/ramazan_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/timezone_service.dart';
import 'package:zikirmatik/widgets/app_dialogs.dart';

String _iki(int n) => n.toString().padLeft(2, '0');

String _isoTarih(DateTime t) => '${t.year}-${_iki(t.month)}-${_iki(t.day)}';

String _dmyTarih(DateTime t) => '${_iki(t.day)}.${_iki(t.month)}.${t.year}';

List<Map<String, dynamic>> _aladhanTakvimGunleri(
  DateTime baslangic,
  int gunSayisi, {
  required double lat,
  required double lon,
  required String timezone,
  String imsak = '05:15',
}) {
  return List.generate(gunSayisi, (i) {
    final g = DateTime(baslangic.year, baslangic.month, baslangic.day + i);
    return {
      'timings': {
        'Fajr': imsak,
        'Sunrise': '06:50',
        'Dhuhr': '12:30',
        'Asr': '15:10',
        'Maghrib': '17:40',
        'Isha': '19:15',
      },
      'date': {
        'gregorian': {
          'date': '${_iki(g.day)}-${_iki(g.month)}-${g.year}',
          'day': _iki(g.day),
          'month': {'number': g.month},
          'year': '${g.year}',
        },
        'hijri': {
          'day': '10',
          'month': {'number': 8},
          'year': '1448',
        },
      },
      'meta': {
        'timezone': timezone,
        'latitude': lat,
        'longitude': lon,
      },
    };
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const notifChannel = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );
  const permChannel = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );
  const tzChannel = MethodChannel('flutter_timezone');

  setUpAll(() {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
    AndroidFlutterLocalNotificationsPlugin.registerWith();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    PrayerService.debugResetCaches();
    NotificationService.debugReset();
    debugResetLocalTimezone();
    await StorageService.init();
    LanguageManager.init('tr');
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(notifChannel, (call) async {
      switch (call.method) {
        case 'pendingNotificationRequests':
        case 'getActiveNotifications':
          return <Map<String, dynamic>>[];
        case 'canScheduleExactNotifications':
          return true;
        default:
          return true;
      }
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permChannel, (call) async {
      if (call.method == 'checkPermissionStatus') return 1;
      if (call.method == 'requestPermissions') {
        final args = call.arguments as List?;
        return {for (final item in args ?? const []) item: 1};
      }
      return 1;
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(tzChannel, (call) async {
      if (call.method == 'getLocalTimezone') return 'Europe/Istanbul';
      return null;
    });
  });

  tearDown(() {
    PrayerService.debugResetCaches();
    PrayerService.httpClient = http.Client();
    NotificationService.debugReset();
    debugResetLocalTimezone();
    LanguageManager.init('tr');
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(notifChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(tzChannel, null);
  });

  testWidgets(
    'Ana ekran arka planda son_bildirim_tarihi bugun olsa bile bayat vakitleri resumed aninda yeniler',
    (tester) async {
      final bugun = PrayerService.turkiyeSimdi();
      final bugunIso = _isoTarih(bugun);
      final dun = DateTime(bugun.year, bugun.month, bugun.day - 1);
      final dunIso = _isoTarih(dun);

      final atomik = jsonEncode({
        'sehir': 'ISTANBUL',
        'ayar': '13-1-0',
        'tarih': dunIso,
        'timezone': 'Europe/Istanbul',
        'veri': {
          '_timezone': 'Europe/Istanbul',
          'iso': dunIso,
          'tarih': _dmyTarih(dun),
          'Fajr': '04:01',
          'Sunrise': '05:31',
          'Dhuhr': '12:01',
          'Asr': '15:01',
          'Maghrib': '18:01',
          'Isha': '19:31',
          'imsak': '04:01',
          'gunes': '05:31',
          'ogle': '12:01',
          'ikindi': '15:01',
          'aksam': '18:01',
          'yatsi': '19:31',
        },
      });

      SharedPreferences.setMockInitialValues({
        'secili sehir': 'İSTANBUL',
        'cache_vakitler_atomik_v1': atomik,
        'son_bildirim_tarihi': bugunIso,
      });
      StorageService.debugReset();
      await StorageService.init();

      var agAcik = false;
      PrayerService.httpClient = MockClient((request) async {
        if (!agAcik) {
          return http.Response('gecici hata', 500);
        }
        if (request.url.host.contains('imsakiyem.com')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'code': 200,
              'data': List.generate(10, (i) {
                final g = DateTime(bugun.year, bugun.month, bugun.day + i);
                return {
                  'date': _isoTarih(g),
                  'times': {
                    'imsak': '06:22',
                    'gunes': '07:55',
                    'ogle': '13:10',
                    'ikindi': '15:40',
                    'aksam': '18:05',
                    'yatsi': '19:35',
                  },
                  'hijri_date': {'day': 20, 'month': 7, 'year': 1448},
                };
              }),
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('yok', 500);
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const MyHomePage(title: 'Zikirmatik'),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pump();

      expect(find.text('04:01'), findsWidgets);

      agAcik = true;
      PrayerService.debugResetCaches();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump();

      expect(find.text('06:22'), findsWidgets);
      expect(find.text('04:01'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'Ozel sehir aylik Aladhan onbellegi lat/lon saklar ve kible sehir yedeginde kullanilir',
    (tester) async {
      final bugun = DateTime.now();
      final yarin = DateTime(bugun.year, bugun.month, bugun.day + 1);
      final takvim = _aladhanTakvimGunleri(
        bugun,
        5,
        lat: 48.7758,
        lon: 9.1829,
        timezone: 'Europe/Berlin',
      );

      PrayerService.httpClient = MockClient((request) async {
        if (request.url.path.contains('calendarByAddress')) {
          return http.Response(
            jsonEncode({'data': takvim}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('yok', 500);
      });

      await StorageService.saveCity('STUTTGART');
      await tester.runAsync(() => PrayerService.fetchMonthlyPrayerTimes('STUTTGART'));
      PrayerService.debugResetCaches();
      PrayerService.debugSunniSimdi = DateTime(
        yarin.year,
        yarin.month,
        yarin.day,
        12,
      );

      final ertesiGun = await tester.runAsync(
        () => PrayerService.cachedPrayerTimes(
          'STUTTGART',
          anyDate: true,
        ),
      );
      expect(ertesiGun, isNotNull);
      expect(ertesiGun!['_lat'], closeTo(48.7758, 0.0001));
      expect(ertesiGun['_lon'], closeTo(9.1829, 0.0001));

      final beklenenKm = kabeMesafesiKmHesapla(48.7758, 9.1829).round();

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
      expect(
        tester
            .widget<Text>(find.byKey(const Key('kible_kabe_mesafe_deger')))
            .data,
        '$beklenenKm km',
      );
    },
  );

  testWidgets(
    'Sehir secilmemisken kible sehir yedek butonu uyari gosterir',
    (tester) async {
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

      expect(find.text(ceviri('sehir_secin_uyari')), findsWidgets);
    },
  );

  test(
    'fetchMonthlyPrayerTimes onbellekten okurken gecmis gunleri ayiklar',
    () async {
      final bugun = PrayerService.turkiyeSimdi();
      final baslangic = DateTime(bugun.year, bugun.month, bugun.day - 15);
      final liste = List.generate(45, (i) {
        final g = DateTime(baslangic.year, baslangic.month, baslangic.day + i);
        return {
          'tarih': _dmyTarih(g),
          'iso': _isoTarih(g),
          'imsak': '05:00',
          'gunes': '06:30',
          'ogle': '12:30',
          'ikindi': '15:30',
          'aksam': '18:30',
          'yatsi': '20:00',
        };
      });

      final atomik = jsonEncode({
        'sehir': 'ISTANBUL',
        'ayar': '13-1-0',
        'zaman': DateTime.now().millisecondsSinceEpoch,
        'ay': _isoTarih(bugun).substring(0, 7),
        'timezone': 'Europe/Istanbul',
        'veri': liste,
      });

      SharedPreferences.setMockInitialValues({
        'cache_aylik_vakitler_atomik_v1': atomik,
      });
      PrayerService.debugResetCaches();

      final sonuc = await PrayerService.fetchMonthlyPrayerTimes('İSTANBUL');
      expect(sonuc.first['iso'], _isoTarih(bugun));
      expect(sonuc.length, 30);

      final ikinci = await PrayerService.fetchMonthlyPrayerTimes('İSTANBUL');
      expect(ikinci.first['iso'], _isoTarih(bugun));
      expect(ikinci.length, 30);
    },
  );

  testWidgets(
    'RamazanPage imsakiye 75. indeksteki bugun satirini gercek yukseklikle gorunur alana kaydirir',
    (tester) async {
      final bugun = PrayerService.turkiyeSimdi();
      final baslangic = DateTime(bugun.year, bugun.month, bugun.day - 75);
      final liste = List.generate(110, (i) {
        final g = DateTime(baslangic.year, baslangic.month, baslangic.day + i);
        return {
          'tarih': _dmyTarih(g),
          'iso': _isoTarih(g),
          'imsak': '05:00',
          'gunes': '06:30',
          'ogle': '12:30',
          'ikindi': '15:30',
          'aksam': '18:30',
          'yatsi': '20:00',
        };
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: RamazanPage(
            sehir: 'İSTANBUL',
            baslangicSekme: 1,
            veriYukleyici: (_) async => liste,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final bugunSatiri = find.byKey(const Key('imsakiye_bugun_satiri'));
      expect(bugunSatiri, findsOneWidget);

      final listRect = tester.getRect(find.byType(ListView));
      final bugunRect = tester.getRect(bugunSatiri);
      expect(bugunRect.top, greaterThanOrEqualTo(listRect.top));
      expect(bugunRect.bottom, lessThanOrEqualTo(listRect.bottom));
    },
  );

  testWidgets(
    'bildirimSecenekleriGoster bos vakitlerle acildiginda disk onbellegini kullanarak imzayi gunceller',
    (tester) async {
      final bugun = PrayerService.turkiyeSimdi();
      final bugunIso = _isoTarih(bugun);
      final atomik = jsonEncode({
        'sehir': 'ISTANBUL',
        'ayar': '13-1-0',
        'tarih': bugunIso,
        'timezone': 'Europe/Istanbul',
        'veri': {
          '_timezone': 'Europe/Istanbul',
          'iso': bugunIso,
          'tarih': _dmyTarih(bugun),
          'Fajr': '05:10',
          'Sunrise': '06:40',
          'Dhuhr': '12:50',
          'Asr': '15:30',
          'Maghrib': '18:10',
          'Isha': '19:40',
        },
      });

      SharedPreferences.setMockInitialValues({
        'secili sehir': 'İSTANBUL',
        'cache_vakitler_atomik_v1': atomik,
      });
      StorageService.debugReset();
      await StorageService.init();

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
        find.text(ceviri('sessiz_saatler')),
        200,
        scrollable: sheetScrollable,
      );
      await tester.pumpAndSettle();

      final satir = find.ancestor(
        of: find.text(ceviri('sessiz_saatler')),
        matching: find.byType(Row),
      );
      final anahtar = find.descendant(
        of: satir.first,
        matching: find.byType(Switch),
      );
      await tester.tap(anahtar);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      final imza = prefs.getString('son_bildirim_imzasi');
      expect(imza, isNotNull);
      expect(imza, contains('1380-360'));
    },
  );
}
