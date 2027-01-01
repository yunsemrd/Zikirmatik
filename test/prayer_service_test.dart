import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/prayer_service.dart';

MockClient _mockClient() {
  return MockClient((request) async {
    final host = request.url.host;

    if (host.contains('mtopal.dev')) {
      final now = DateTime.now().toUtc().add(const Duration(hours: 3));
      String p(int v) => v.toString().padLeft(2, '0');
      final bugun = '${p(now.day)}.${p(now.month)}.${now.year}';
      return http.Response(
        jsonEncode([
          {
            'Imsak': '06:00',
            'Gunes': '07:27',
            'Ogle': '12:44',
            'Ikindi': '15:26',
            'Aksam': '17:51',
            'Yatsi': '19:13',
            'MiladiTarihKisa': bugun,
            'MiladiTarihKisaIso8601': bugun,
          },
        ]),
        200,
        headers: {'content-type': 'application/json'},
      );
    }

    if (host.contains('aladhan.com')) {
      return http.Response(
        jsonEncode({
          'data': {
            'timings': {
              'Fajr': '05:11',
              'Sunrise': '06:59',
              'Dhuhr': '11:49',
              'Asr': '14:02',
              'Maghrib': '16:28',
              'Isha': '18:10',
            },
            'meta': {'timezone': 'Europe/London'},
          },
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }

    return http.Response('Bilinmeyen adres', 404);
  });
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PrayerService.httpClient = _mockClient();
    PrayerService.debugResetCaches();
  });

  tearDown(() {
    PrayerService.httpClient = http.Client();
    PrayerService.debugResetCaches();
  });

  test('DÜZCE için vakitler Diyanet formatında gelir', () async {
    final times = await PrayerService.fetchPrayerTimes('DÜZCE');
    expect(times, isNotEmpty);
    expect(times['Fajr'], isNotNull);
    expect(times['Sunrise'], isNotNull);
    expect(times['Dhuhr'], isNotNull);
    expect(times['Asr'], isNotNull);
    expect(times['Maghrib'], isNotNull);
    expect(times['Isha'], isNotNull);
    expect(times['Fajr'].toString().contains(':'), isTrue);
    expect(times['_timezone'], 'Europe/Istanbul');
  });

  test('İSTANBUL için vakitler gelir', () async {
    final times = await PrayerService.fetchPrayerTimes('İSTANBUL');
    expect(times, isNotEmpty);
    expect(times['Fajr'], isNotNull);
  });

  test(
    'Yurt dışı şehir (LONDRA) Aladhan ile ve saat dilimiyle gelir',
    () async {
      final times = await PrayerService.fetchPrayerTimes('LONDRA (LONDON)');
      expect(times, isNotEmpty);
      expect(times['Fajr'], isNotNull);
      expect(times['_timezone'], 'Europe/London');
    },
  );

  test('Kayıtlı KAHİRE (CAIRO) Aladhan sorgusuna Cairo olarak gider', () async {
    String? gidenSehir;
    PrayerService.httpClient = MockClient((request) async {
      gidenSehir = request.url.queryParameters['city'];
      return http.Response(
        jsonEncode({
          'data': {
            'timings': {
              'Fajr': '05:00',
              'Sunrise': '06:30',
              'Dhuhr': '12:00',
              'Asr': '15:00',
              'Maghrib': '17:30',
              'Isha': '19:00',
            },
            'meta': {'timezone': 'Africa/Cairo'},
          },
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final times = await PrayerService.fetchPrayerTimes('KAHİRE (CAIRO)');
    expect(gidenSehir, 'CAIRO');
    expect(times['Fajr'], '05:00');
    expect(times['_timezone'], 'Africa/Cairo');
  });

  test('Koordinata göre vakitler gelir', () async {
    final times = await PrayerService.fetchPrayerTimes('41.01, 28.97');
    expect(times, isNotEmpty);
    expect(times['Fajr'], isNotNull);
  });

  test('Önbellek sadece aynı şehir ve aynı gün için kullanılır', () async {
    await PrayerService.fetchPrayerTimes('DÜZCE');

    PrayerService.httpClient = MockClient(
      (_) async => http.Response('hata', 500),
    );

    final ayniSehir = await PrayerService.fetchPrayerTimes('DÜZCE');
    expect(ayniSehir, isNotEmpty);
    expect(ayniSehir['Fajr'], isNotNull);

    await expectLater(
      PrayerService.fetchPrayerTimes('ANKARA'),
      throwsException,
    );
  });

  test('Aynı şehir için eşzamanlı çağrılar tek istek yapar', () async {
    PrayerService.debugSunniSimdi = DateTime(2026, 6, 15, 12);
    addTearDown(() => PrayerService.debugSunniSimdi = null);
    var istekSayisi = 0;
    final now = DateTime(2026, 6, 15, 12);
    String p(int v) => v.toString().padLeft(2, '0');
    final gunler = List.generate(10, (i) {
      final gun = now.add(Duration(days: i));
      final iso = '${gun.year}-${p(gun.month)}-${p(gun.day)}';
      return [iso, '06:00', '07:27', '12:44', '15:26', '17:51', '19:13'];
    });
    final paketBytes = gzip.encode(
      utf8.encode(
        jsonEncode({
          'yil': now.year,
          'timezone': 'Europe/Istanbul',
          'kaynak': 'Diyanet',
          'iller': {'9335': gunler},
        }),
      ),
    );

    PrayerService.httpClient = MockClient((request) async {
      istekSayisi++;
      await Future<void>.delayed(const Duration(milliseconds: 50));
      if (request.url.host.contains('github.com')) {
        return http.Response.bytes(paketBytes, 200);
      }
      return http.Response('unexpected', 404);
    });

    final sonuclar = await Future.wait([
      PrayerService.fetchPrayerTimes('BURSA'),
      PrayerService.fetchPrayerTimes('BURSA'),
      PrayerService.fetchPrayerTimes('BURSA'),
    ]);

    expect(istekSayisi, 1);
    for (final sonuc in sonuclar) {
      expect(sonuc['Fajr'], '06:00');
    }
  });

  test('Başarısız istek kısa süre tekrar denenmez, force atlar', () async {
    var istekSayisi = 0;
    PrayerService.httpClient = MockClient((_) async {
      istekSayisi++;
      return http.Response('hata', 500);
    });

    await expectLater(PrayerService.fetchPrayerTimes('RIZE'), throwsException);
    final ilkDeneme = istekSayisi;
    expect(ilkDeneme, greaterThan(0));

    await expectLater(PrayerService.fetchPrayerTimes('RIZE'), throwsException);
    expect(istekSayisi, ilkDeneme);

    await expectLater(
      PrayerService.fetchPrayerTimes('RIZE', force: true),
      throwsException,
    );
    expect(istekSayisi, greaterThan(ilkDeneme));
  });

  test(
    'Aladhan saat dilimi eklerini temizler ve SİNGAPUR/İSLAMABAD adını düzeltir',
    () async {
      final istenenSehirler = <String>[];

      PrayerService.httpClient = MockClient((request) async {
        final cityParam = request.url.queryParameters['city'];
        if (cityParam != null) {
          istenenSehirler.add(cityParam);
        }
        return http.Response(
          jsonEncode({
            'data': {
              'timings': {
                'Fajr': '05:42 (CET)',
                'Sunrise': '07:15 (CET)',
                'Dhuhr': '12:20 (CET)',
                'Asr': '14:45 (CET)',
                'Maghrib': '16:30 (+03)',
                'Isha': '18:05 (+03)',
              },
              'meta': {'timezone': 'Asia/Singapore'},
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final singapur = await PrayerService.fetchPrayerTimes('SİNGAPUR');
      expect(istenenSehirler, contains('Singapore'));
      expect(singapur['Fajr'], '05:42');
      expect(singapur['Sunrise'], '07:15');
      expect(singapur['Dhuhr'], '12:20');
      expect(singapur['Asr'], '14:45');
      expect(singapur['Maghrib'], '16:30');
      expect(singapur['Isha'], '18:05');
      expect(singapur['imsak'], '05:42');
      expect(singapur['gunes'], '07:15');
      expect(singapur['ogle'], '12:20');
      expect(singapur['ikindi'], '14:45');
      expect(singapur['aksam'], '16:30');
      expect(singapur['yatsi'], '18:05');

      final islamabad = await PrayerService.fetchPrayerTimes('İSLAMABAD');
      expect(istenenSehirler, contains('Islamabad'));
      expect(islamabad['Fajr'], '05:42');

      final koordinat = await PrayerService.fetchPrayerTimesByCoordinates(
        1.3521,
        103.8198,
      );
      expect(koordinat['Fajr'], '05:42');
      expect(koordinat['imsak'], '05:42');
      expect(koordinat['Maghrib'], '16:30');
      expect(koordinat['aksam'], '16:30');
    },
  );

  test(
    'Listede olmayan özel şehir timingsByAddress ve calendarByAddress kullanır, meta koordinatlarını çıkarır',
    () async {
      final istekler = <Uri>[];
      final now = DateTime(2026, 6, 15, 12);
      PrayerService.debugSunniSimdi = now;
      addTearDown(() => PrayerService.debugSunniSimdi = null);
      String p(int v) => v.toString().padLeft(2, '0');
      final aylikGunler = List.generate(30, (i) {
        final gun = now.add(Duration(days: i));
        return {
          'timings': {
            'Fajr': '05:10 (CEST)',
            'Sunrise': '06:55 (CEST)',
            'Dhuhr': '13:30 (CEST)',
            'Asr': '17:15 (CEST)',
            'Maghrib': '20:10 (CEST)',
            'Isha': '21:55 (CEST)',
          },
          'date': {
            'gregorian': {'date': '${p(gun.day)}-${p(gun.month)}-${gun.year}'},
          },
          'meta': {
            'timezone': 'Europe/Amsterdam',
            'latitude': 51.9244,
            'longitude': 4.4777,
          },
        };
      });

      PrayerService.httpClient = MockClient((request) async {
        istekler.add(request.url);
        if (request.url.path.contains('calendarByAddress')) {
          return http.Response(
            jsonEncode({'data': aylikGunler}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({
            'data': {
              'timings': {
                'Fajr': '05:10 (CEST)',
                'Sunrise': '06:55 (CEST)',
                'Dhuhr': '13:30 (CEST)',
                'Asr': '17:15 (CEST)',
                'Maghrib': '20:10 (CEST)',
                'Isha': '21:55 (CEST)',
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

      final gunluk = await PrayerService.fetchPrayerTimes('ROTTERDAM');
      expect(istekler.length, 1);
      expect(istekler.first.path, contains('timingsByAddress'));
      expect(istekler.first.path, isNot(contains('timingsByCity')));
      expect(istekler.first.queryParameters['address'], 'ROTTERDAM');
      expect(istekler.first.queryParameters.containsKey('city'), isFalse);
      expect(istekler.first.queryParameters.containsKey('country'), isFalse);
      expect(gunluk['Fajr'], '05:10');
      expect(gunluk['_timezone'], 'Europe/Amsterdam');
      expect(gunluk['_lat'], 51.9244);
      expect(gunluk['_lon'], 4.4777);

      final onbellek = await PrayerService.cachedPrayerTimes(
        'ROTTERDAM',
        anyDate: true,
      );
      expect(onbellek, isNotNull);
      expect(onbellek!['_lat'], 51.9244);
      expect(onbellek['_lon'], 4.4777);

      final aylik = await PrayerService.fetchMonthlyPrayerTimes('ROTTERDAM');
      expect(istekler.length, 2);
      expect(istekler[1].path, contains('calendarByAddress'));
      expect(istekler[1].path, isNot(contains('calendarByCity')));
      expect(istekler[1].queryParameters['address'], 'ROTTERDAM');
      expect(istekler[1].queryParameters.containsKey('city'), isFalse);
      expect(istekler[1].queryParameters.containsKey('country'), isFalse);
      expect(aylik, isNotEmpty);
      expect(aylik.first['imsak'], '05:10');
    },
  );

  test(
    'Aladhan meta string koordinatlarını kabul eder, geçersizleri yoksayar',
    () async {
      PrayerService.httpClient = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'data': {
              'timings': {
                'Fajr': '05:00',
                'Sunrise': '06:30',
                'Dhuhr': '12:30',
                'Asr': '16:00',
                'Maghrib': '19:00',
                'Isha': '20:30',
              },
              'meta': {
                'timezone': 'Europe/Amsterdam',
                'latitude': '51.9244',
                'longitude': '4.4777',
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final gecerli = await PrayerService.fetchPrayerTimes('UTRECHT');
      expect(gecerli['_lat'], 51.9244);
      expect(gecerli['_lon'], 4.4777);

      PrayerService.httpClient = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'data': {
              'timings': {
                'Fajr': '05:00',
                'Sunrise': '06:30',
                'Dhuhr': '12:30',
                'Asr': '16:00',
                'Maghrib': '19:00',
                'Isha': '20:30',
              },
              'meta': {
                'timezone': 'Europe/Amsterdam',
                'latitude': 95.0,
                'longitude': 4.4777,
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final gecersiz = await PrayerService.fetchPrayerTimes('EINDHOVEN');
      expect(gecersiz.containsKey('_lat'), isFalse);
      expect(gecersiz.containsKey('_lon'), isFalse);
    },
  );
}
