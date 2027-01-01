import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:zikirmatik/prayer_service.dart';

String _ikiHane(int v) => v.toString().padLeft(2, '0');

String _iso(DateTime gun) =>
    '${gun.year}-${_ikiHane(gun.month)}-${_ikiHane(gun.day)}';

String _dmy(DateTime gun) =>
    '${_ikiHane(gun.day)}.${_ikiHane(gun.month)}.${gun.year}';

String _dmyTire(DateTime gun) =>
    '${_ikiHane(gun.day)}-${_ikiHane(gun.month)}-${gun.year}';

List<Map<String, String>> _aylikListe(
  DateTime baslangic,
  int gunSayisi, {
  int baslangicDakika = 10,
}) {
  return List.generate(gunSayisi, (i) {
    final gun = baslangic.add(Duration(days: i));
    final dakika = _ikiHane(baslangicDakika + (i % 40));
    return {
      'tarih': _dmy(gun),
      'iso': _iso(gun),
      'imsak': '06:$dakika',
      'gunes': '07:$dakika',
      'ogle': '12:$dakika',
      'ikindi': '15:$dakika',
      'aksam': '17:$dakika',
      'yatsi': '19:$dakika',
    };
  });
}

List<Map<String, dynamic>> _imsakiyemListe(
  DateTime baslangic,
  int gunSayisi, {
  int baslangicDakika = 10,
}) {
  return List.generate(gunSayisi, (i) {
    final gun = baslangic.add(Duration(days: i));
    final dakika = _ikiHane(baslangicDakika + (i % 40));
    return {
      'date': '${_iso(gun)}T00:00:00.000Z',
      'times': {
        'imsak': '06:$dakika',
        'gunes': '07:$dakika',
        'ogle': '12:$dakika',
        'ikindi': '15:$dakika',
        'aksam': '17:$dakika',
        'yatsi': '19:$dakika',
      },
    };
  });
}

List<Map<String, dynamic>> _diyanetListe(DateTime baslangic, int gunSayisi) {
  return List.generate(gunSayisi, (i) {
    final gun = baslangic.add(Duration(days: i));
    final dakika = _ikiHane(10 + (i % 40));
    return {
      'Imsak': '06:$dakika',
      'Gunes': '07:$dakika',
      'Ogle': '12:$dakika',
      'Ikindi': '15:$dakika',
      'Aksam': '17:$dakika',
      'Yatsi': '19:$dakika',
      'MiladiTarihKisa': _dmy(gun),
      'MiladiTarihKisaIso8601': '${_iso(gun)}T00:00:00',
    };
  });
}

List<Map<String, dynamic>> _aladhanAylik(
  DateTime baslangic,
  int gunSayisi, {
  String timezone = 'Europe/London',
}) {
  return List.generate(gunSayisi, (i) {
    final gun = baslangic.add(Duration(days: i));
    return {
      'timings': {
        'Fajr': '05:11 (GMT)',
        'Sunrise': '06:59 (GMT)',
        'Dhuhr': '11:49 (GMT)',
        'Asr': '14:02 (GMT)',
        'Maghrib': '16:28 (GMT)',
        'Isha': '18:10 (GMT)',
      },
      'date': {
        'gregorian': {'date': _dmyTire(gun)},
      },
      'meta': {'timezone': timezone},
    };
  });
}

Map<String, dynamic> _aladhanTekGun({String fajr = '04:00'}) {
  return {
    'data': {
      'timings': {
        'Fajr': fajr,
        'Sunrise': '05:30',
        'Dhuhr': '11:49',
        'Asr': '14:02',
        'Maghrib': '16:28',
        'Isha': '18:10',
      },
      'meta': {'timezone': 'Europe/London'},
    },
  };
}

Map<String, Object> _aylikOnbellekDegeri({
  required String sehir,
  required List<Map<String, String>> liste,
  String ayar = '13-1-0',
  DateTime? zaman,
  String? ay,
  String timezone = 'Europe/Istanbul',
}) {
  final bugun = PrayerService.turkiyeSimdi();
  return {
    'cache_aylik_vakitler_sehir': sehir,
    'cache_aylik_vakitler_ayar': ayar,
    'cache_aylik_vakitler_json': jsonEncode(liste),
    'cache_aylik_vakitler_zaman':
        (zaman ?? DateTime.now()).millisecondsSinceEpoch,
    'cache_aylik_vakitler_ay': ay ?? '${bugun.year}-${_ikiHane(bugun.month)}',
    'cache_aylik_vakitler_timezone': timezone,
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(tzdata.initializeTimeZones);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PrayerService.debugResetCaches();
    PrayerService.httpClient = MockClient(
      (_) async => http.Response('hata', 500),
    );
  });

  tearDown(() {
    PrayerService.httpClient = http.Client();
    PrayerService.debugResetCaches();
  });

  test('Geçerli aylık önbellek bugünü içeriyorsa ağ isteği atılmaz', () async {
    var istekSayisi = 0;
    PrayerService.httpClient = MockClient((_) async {
      istekSayisi++;
      return http.Response('hata', 500);
    });

    final bugun = PrayerService.turkiyeSimdi();
    final liste = _aylikListe(bugun, 15);
    SharedPreferences.setMockInitialValues(
      _aylikOnbellekDegeri(sehir: 'DUZCE', liste: liste),
    );
    PrayerService.debugResetCaches();

    final sonuc = await PrayerService.fetchPrayerTimes('DÜZCE');

    expect(istekSayisi, 0);
    expect(sonuc['imsak'], liste.first['imsak']);
    expect(sonuc['Fajr'], liste.first['imsak']);
    expect(sonuc['_timezone'], 'Europe/Istanbul');
  });

  test('Aylık listede 5 günden az kalınca arka planda yenilenir', () async {
    var istekSayisi = 0;
    final bugun = PrayerService.turkiyeSimdi();
    final kisaListe = _aylikListe(bugun, 4);
    SharedPreferences.setMockInitialValues(
      _aylikOnbellekDegeri(sehir: 'DUZCE', liste: kisaListe),
    );
    PrayerService.debugResetCaches();

    final uzunImsakiyem = _imsakiyemListe(bugun, 30);
    final uzunListe = _diyanetListe(bugun, 30);
    PrayerService.httpClient = MockClient((request) async {
      istekSayisi++;
      if (request.url.host.contains('imsakiyem.com')) {
        return http.Response(
          jsonEncode({'success': true, 'code': 200, 'data': uzunImsakiyem}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response(
        jsonEncode(uzunListe),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final sonuc = await PrayerService.fetchPrayerTimes('DÜZCE');
    expect(sonuc['imsak'], kisaListe.first['imsak']);

    await PrayerService.debugAylikArkaPlanYenilemesiniBekle();

    expect(istekSayisi, greaterThan(0));
    final guncel = await PrayerService.fetchMonthlyPrayerTimes('DÜZCE');
    expect(guncel.length, 30);
  });

  test('Ay sınırında sonraki ay verisi tekrarsız ve sıralı birleşir', () async {
    final simdi = DateTime(2026, 12, 29, 12);
    PrayerService.debugSunniSimdi = simdi;
    addTearDown(() => PrayerService.debugSunniSimdi = null);

    final ilkAy = _aladhanAylik(simdi, 3);
    final sonrakiAy = DateTime(simdi.year, simdi.month + 1, 1);
    final sonrakiAyListe = _aladhanAylik(sonrakiAy, 20);

    PrayerService.httpClient = MockClient((request) async {
      final segments = request.url.pathSegments;
      final takvimIndex = segments.indexWhere(
        (parca) =>
            parca == 'calendarByCity' ||
            parca == 'calendarByAddress' ||
            parca == 'calendar',
      );
      if (takvimIndex == -1 || segments.length < takvimIndex + 2) {
        return http.Response('hata', 500);
      }
      final yil = int.tryParse(segments[takvimIndex + 1]);
      if (segments.length == takvimIndex + 2) {
        final Map<String, dynamic>? yearlyData = (yil == simdi.year)
            ? {'12': ilkAy}
            : (yil == sonrakiAy.year)
            ? {'1': sonrakiAyListe}
            : null;
        if (yearlyData == null) return http.Response('hata', 500);
        return http.Response(
          jsonEncode({'data': yearlyData}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      final ay = int.tryParse(segments[takvimIndex + 2]);
      final data = (yil == simdi.year && ay == simdi.month)
          ? ilkAy
          : (yil == sonrakiAy.year && ay == sonrakiAy.month)
          ? sonrakiAyListe
          : const <Map<String, dynamic>>[];
      if (data.isEmpty) return http.Response('hata', 500);
      return http.Response(
        jsonEncode({'data': data}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final liste = await PrayerService.fetchMonthlyPrayerTimes(
      'LONDRA (LONDON)',
    );

    expect(liste.length, 23);
    expect(liste.map((gun) => gun['iso']).toSet().length, liste.length);
    for (var i = 1; i < liste.length; i++) {
      expect(
        (liste[i - 1]['iso'] ?? '').compareTo(liste[i]['iso'] ?? ''),
        lessThan(0),
      );
    }
  });

  test('Ayar imzası değişince eski aylık önbellek yok sayılır', () async {
    var istekSayisi = 0;
    final bugun = PrayerService.turkiyeSimdi();
    final eskiListe = _aylikListe(bugun, 15, baslangicDakika: 30);
    SharedPreferences.setMockInitialValues(
      _aylikOnbellekDegeri(sehir: 'DUZCE', liste: eskiListe, ayar: '3-1-0'),
    );
    PrayerService.debugResetCaches();

    final yeniListe = _imsakiyemListe(bugun, 15);
    PrayerService.httpClient = MockClient((request) async {
      if (request.url.host.contains('imsakiyem.com')) {
        istekSayisi++;
        return http.Response(
          jsonEncode({'success': true, 'code': 200, 'data': yeniListe}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('hata', 500);
    });

    final sonuc = await PrayerService.fetchPrayerTimes('DÜZCE');

    expect(istekSayisi, 1);
    expect(sonuc['imsak'], '06:10');
    expect(sonuc['imsak'], isNot(eskiListe.first['imsak']));
  });

  test('Bugün aylık listede yoksa günlük akışa düşülür', () async {
    var gunlukIstek = 0;
    final simdi = DateTime(2026, 6, 15, 12);
    PrayerService.debugSunniSimdi = simdi;
    addTearDown(() => PrayerService.debugSunniSimdi = null);
    final yarin = DateTime(simdi.year, simdi.month, simdi.day + 1);
    final aylik = _aylikListe(yarin, 10);
    SharedPreferences.setMockInitialValues(
      _aylikOnbellekDegeri(
        sehir: 'LONDRA (LONDON)',
        liste: aylik,
        timezone: 'Europe/London',
        zaman: simdi,
        ay: '${simdi.year}-${_ikiHane(simdi.month)}',
      ),
    );
    PrayerService.debugResetCaches();

    PrayerService.httpClient = MockClient((request) async {
      if (request.url.path.contains('timingsByCity')) {
        gunlukIstek++;
        return http.Response(
          jsonEncode(_aladhanTekGun()),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path.contains('calendarByCity')) {
        return http.Response(
          jsonEncode({'data': _aladhanAylik(simdi, 10)}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('hata', 500);
    });

    final sonuc = await PrayerService.fetchPrayerTimes('LONDRA (LONDON)');
    await PrayerService.debugAylikArkaPlanYenilemesiniBekle();

    expect(gunlukIstek, greaterThan(0));
    expect(sonuc['Fajr'], '04:00');
  });

  test(
    'imsakiyem/yearly geçmiş günleri eler, UTC tarihini kaydırmadan ve 6 vakti ayrıştırır',
    () async {
      final bugun = DateTime(2026, 6, 15, 0, 30);
      PrayerService.debugSunniSimdi = bugun;
      addTearDown(() => PrayerService.debugSunniSimdi = null);

      final baslangic = bugun.subtract(const Duration(days: 2));
      final sahte = List.generate(43, (i) {
        final gun = baslangic.add(Duration(days: i));
        final dk = _ikiHane(10 + (i % 40));
        return {
          'date': '${_iso(gun)}T00:00:00.000Z',
          'times': {
            'imsak': '04:$dk',
            'gunes': '05:$dk',
            'ogle': '13:$dk',
            'ikindi': '16:$dk',
            'aksam': '20:$dk',
            'yatsi': '21:$dk',
          },
        };
      });

      PrayerService.httpClient = MockClient((request) async {
        if (request.url.host.contains('imsakiyem.com') &&
            request.url.path.contains('/api/prayer-times/') &&
            request.url.path.endsWith('/yearly')) {
          return http.Response(
            jsonEncode({'success': true, 'code': 200, 'data': sahte}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('hata', 500);
      });

      final liste = await PrayerService.fetchMonthlyPrayerTimes('İSTANBUL');

      expect(liste.length, 41);
      expect(liste.any((g) => g['iso'] == '2026-06-13'), isFalse);
      expect(liste.any((g) => g['iso'] == '2026-06-14'), isFalse);
      expect(liste.first['iso'], '2026-06-15');
      expect(liste.first['tarih'], '15.06.2026');
      expect(liste.first['imsak'], '04:12');
      expect(liste.first['gunes'], '05:12');
      expect(liste.first['ogle'], '13:12');
      expect(liste.first['ikindi'], '16:12');
      expect(liste.first['aksam'], '20:12');
      expect(liste.first['yatsi'], '21:12');
      expect(liste.last['iso'], '2026-07-25');
    },
  );

  test(
    'imsakiyem 429 cooldown süresince emushaf yedeğine geçer ve force çağrısında tekrar denenmez',
    () async {
      final bugun = DateTime(2026, 6, 15, 12);
      PrayerService.debugSunniSimdi = bugun;
      addTearDown(() => PrayerService.debugSunniSimdi = null);

      final cagrilanHostlar = <String>[];
      final emushafYanit = _diyanetListe(bugun, 30);

      PrayerService.httpClient = MockClient((request) async {
        cagrilanHostlar.add(request.url.host);
        if (request.url.host.contains('imsakiyem.com')) {
          return http.Response(
            'rate limit',
            429,
            headers: {'retry-after': '300'},
          );
        }
        if (request.url.host.contains('emushaf.net')) {
          return http.Response(
            jsonEncode(emushafYanit),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('hata', 500);
      });

      final ilk = await PrayerService.fetchMonthlyPrayerTimes('İSTANBUL');
      expect(ilk.length, 30);
      expect(cagrilanHostlar, [
        'github.com',
        'ezanvakti.imsakiyem.com',
        'ezanvakti.emushaf.net',
      ]);

      cagrilanHostlar.clear();
      final ikinci = await PrayerService.fetchMonthlyPrayerTimes(
        'İSTANBUL',
        force: true,
      );
      expect(ikinci.length, 30);
      expect(
        cagrilanHostlar.any((h) => h.contains('imsakiyem.com')),
        isFalse,
      );
      expect(
        cagrilanHostlar.any((h) => h.contains('emushaf.net')),
        isTrue,
      );
    },
  );

  test(
    'imsakiyem ve emushaf 500 döndüğünde mtopal yedeğine düşer',
    () async {
      final bugun = DateTime(2026, 6, 15, 12);
      PrayerService.debugSunniSimdi = bugun;
      addTearDown(() => PrayerService.debugSunniSimdi = null);

      final cagrilanHostlar = <String>[];
      final mtopalYanit = _diyanetListe(bugun, 30);

      PrayerService.httpClient = MockClient((request) async {
        cagrilanHostlar.add(request.url.host);
        if (request.url.host.contains('mtopal.dev')) {
          return http.Response(
            jsonEncode(mtopalYanit),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('hata', 500);
      });

      final liste = await PrayerService.fetchMonthlyPrayerTimes('İSTANBUL');
      expect(liste.length, 30);
      expect(cagrilanHostlar, [
        'github.com',
        'ezanvakti.imsakiyem.com',
        'ezanvakti.emushaf.net',
        'namazvakti.mtopal.dev',
      ]);
    },
  );

  test(
    'Yıl sonunda imsakiyem az gün döndürürse emushaf ile tekrarsız ve sıralı birleşir',
    () async {
      final simdi = DateTime(2026, 12, 29, 12);
      PrayerService.debugSunniSimdi = simdi;
      addTearDown(() => PrayerService.debugSunniSimdi = null);

      final imsakiyemKisa = _imsakiyemListe(simdi, 3);
      final emushafUzun = _diyanetListe(simdi, 18);

      PrayerService.httpClient = MockClient((request) async {
        if (request.url.host.contains('imsakiyem.com')) {
          return http.Response(
            jsonEncode({'success': true, 'code': 200, 'data': imsakiyemKisa}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.host.contains('emushaf.net')) {
          return http.Response(
            jsonEncode(emushafUzun),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('hata', 500);
      });

      final liste = await PrayerService.fetchMonthlyPrayerTimes('İSTANBUL');

      expect(liste.length, 18);
      expect(liste.map((g) => g['iso']).toSet().length, liste.length);
      expect(liste.first['iso'], '2026-12-29');
      expect(liste.any((g) => g['iso'] == '2026-12-31'), isTrue);
      expect(liste.any((g) => g['iso'] == '2027-01-01'), isTrue);
      expect(liste.last['iso'], '2027-01-15');
      for (var i = 1; i < liste.length; i++) {
        expect(
          (liste[i - 1]['iso'] ?? '').compareTo(liste[i]['iso'] ?? ''),
          lessThan(0),
        );
      }
    },
  );

  test(
    'Yıllık önbellek 10 günlük zaman damgası ve önceki ay etiketiyle ağ isteği atmaz',
    () async {
      var istekSayisi = 0;
      PrayerService.httpClient = MockClient((_) async {
        istekSayisi++;
        return http.Response('hata', 500);
      });

      final bugun = PrayerService.turkiyeSimdi();
      final oncekiAy = DateTime(bugun.year, bugun.month - 1, 1);
      final oncekiAyStr = '${oncekiAy.year}-${_ikiHane(oncekiAy.month)}';
      final liste = _aylikListe(bugun, 60);

      SharedPreferences.setMockInitialValues(
        _aylikOnbellekDegeri(
          sehir: 'DUZCE',
          liste: liste,
          zaman: bugun.subtract(const Duration(days: 10)),
          ay: oncekiAyStr,
        ),
      );
      PrayerService.debugResetCaches();

      final sonuc = await PrayerService.fetchPrayerTimes('DÜZCE');
      await PrayerService.debugAylikArkaPlanYenilemesiniBekle();

      expect(istekSayisi, 0);
      expect(sonuc['imsak'], liste.first['imsak']);
      expect(sonuc['Fajr'], liste.first['imsak']);
    },
  );
}
