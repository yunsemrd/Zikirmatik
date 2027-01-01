import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:zikirmatik/kerahat_service.dart';
import 'package:zikirmatik/notification_service.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/sonraki_vakit.dart';
import 'package:zikirmatik/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late tz.Location oncekiKonum;

  setUpAll(() {
    tz_data.initializeTimeZones();
    oncekiKonum = tz.local;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    PrayerService.debugResetCaches();
    PrayerService.httpClient = http.Client();
    await StorageService.init();
  });

  tearDown(() {
    PrayerService.httpClient = http.Client();
    PrayerService.debugResetCaches();
    StorageService.debugReset();
    tz.setLocalLocation(oncekiKonum);
  });

  group('KerahatVakitleri ve sonrakiVakitHesapla regresyon testleri', () {
    test('KerahatVakitleri bos birincil anahtarda Turkce yedek anahtara duser', () {
      final kerahat = KerahatVakitleri.hesapla({
        'Sunrise': '',
        'gunes': '06:00',
        'Dhuhr': ' ',
        'ogle': '13:00',
        'Maghrib': null,
        'aksam': '18:00',
      });
      expect(kerahat.bosMu, isFalse);
      expect(kerahat.sabahBitis, '06:45');
      expect(kerahat.ogleBaslangic, '12:15');
      expect(kerahat.aksamBaslangic, '17:15');
    });

    test('KerahatVakitleri saat siniri disindaki degerleri reddeder', () {
      expect(
        () => KerahatVakitleri.saatEkle('25:99', 10),
        throwsFormatException,
      );
      final kerahat = KerahatVakitleri.hesapla({
        'Sunrise': '25:00',
        'Dhuhr': '13:00',
        'Maghrib': '18:00',
      });
      expect(kerahat.bosMu, isTrue);
    });

    test('sonrakiVakitHesapla bos birincil anahtarda yedek anahtara duser', () {
      final sonraki = sonrakiVakitHesapla(
        {
          'Fajr': '',
          'imsak': '05:30',
          'Dhuhr': '13:00',
        },
        DateTime(2026, 11, 25, 4, 0),
      );
      expect(sonraki, isNotNull);
      expect(sonraki!.index, 0);
      expect(sonraki.zaman, DateTime(2026, 11, 25, 5, 30));
    });
  });

  group('PrayerService regresyon testleri', () {
    test('parantez sirasi bozuk sehir adinda RangeError firlatmaz', () async {
      PrayerService.httpClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': {
              'timings': {
                'Fajr': '05:10',
                'Sunrise': '06:45',
                'Dhuhr': '12:40',
                'Asr': '15:30',
                'Maghrib': '18:00',
                'Isha': '19:20',
              },
              'meta': {'timezone': 'Europe/Istanbul'},
            },
          }),
          200,
        );
      });

      final sonuc = await PrayerService.fetchPrayerTimes('ankara )test(');
      expect(sonuc['Fajr'], '05:10');
    });

    test('sinir disi koordinatlar koordinat istegine yonlendirilmez', () async {
      Uri? cagrildi;
      PrayerService.httpClient = MockClient((request) async {
        cagrildi = request.url;
        return http.Response('error', 500);
      });

      await expectLater(
        PrayerService.fetchPrayerTimes('95.0, 200.0'),
        throwsException,
      );
      expect(cagrildi?.path.contains('timingsByAddress'), isTrue);
    });

    test('bozuk Aladhan yaniti TypeError yerine Exception firlatir', () async {
      PrayerService.httpClient = MockClient((request) async {
        return http.Response(jsonEncode({'data': null}), 200);
      });

      await expectLater(
        PrayerService.fetchPrayerTimesByCoordinates(41.0, 29.0),
        throwsException,
      );
    });
  });

  group('NotificationService regresyon testleri', () {
    test('vakitPlanlariniHesapla bos anahtarda yedek anahtara duser ve saat disi degeri atlar', () {
      final istanbul = tz.getLocation('Europe/Istanbul');
      tz.setLocalLocation(istanbul);
      final simdi = tz.TZDateTime(istanbul, 2026, 11, 25, 4, 0);

      final planlar = NotificationService.vakitPlanlariniHesapla(
        {
          'Fajr': '',
          'imsak': '05:15',
          'Sunrise': '25:99',
          'Dhuhr': '12:50',
        },
        konum: istanbul,
        konumSimdi: simdi,
        simdi: simdi,
      );

      expect(planlar.map((p) => p.index).toList(), [0, 2]);
      expect(planlar.first.saat, '05:15');
    });

    test('Cuma ogle sessiz araliga dusunce beklenenIdler tutarli kalir', () async {
      final istanbul = tz.getLocation('Europe/Istanbul');
      tz.setLocalLocation(istanbul);
      await StorageService.saveCumaBildirimi(true);
      await StorageService.saveVakitHatirlatmaFor(2, 10);
      await StorageService.saveSessizSaatler(true);
      await StorageService.saveSessizAraligi(12 * 60 + 30, 13 * 60 + 30);

      final cumaSabah = tz.TZDateTime(istanbul, 2026, 11, 27, 10, 0);
      final plan = NotificationService.bildirimPlaniniHesapla(
        {
          'Fajr': '05:30',
          'Sunrise': '07:00',
          'Dhuhr': '13:00',
          'Asr': '15:30',
          'Maghrib': '18:00',
          'Isha': '19:30',
        },
        konum: istanbul,
        konumSimdi: cumaSabah,
        simdi: cumaSabah,
      );

      expect(plan.vakitPlanlari.any((p) => p.index == 2), isFalse);
      expect(plan.beklenenIdler.contains(22), isFalse);
    });
  });
}
