import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/prayer_service.dart';

String _p(int v) => v.toString().padLeft(2, '0');

String _iso(DateTime d) => '${d.year}-${_p(d.month)}-${_p(d.day)}';

Uint8List _paketOlustur({
  required int yil,
  required Map<String, List<List<String>>> iller,
  String timezone = 'Europe/Istanbul',
}) {
  final jsonBytes = utf8.encode(
    jsonEncode({
      'yil': yil,
      'timezone': timezone,
      'kaynak': 'Diyanet',
      'iller': iller,
    }),
  );
  return Uint8List.fromList(gzip.encode(jsonBytes));
}

List<List<String>> _gunSatirlari(
  DateTime baslangic,
  int gunSayisi, {
  String imsakSaat = '05:30',
}) {
  return List.generate(gunSayisi, (i) {
    final gun = baslangic.add(Duration(days: i));
    return [
      _iso(gun),
      imsakSaat,
      '07:05',
      '12:40',
      '15:20',
      '17:45',
      '19:10',
    ];
  });
}

List<Map<String, dynamic>> _imsakiyemGunleri(
  DateTime baslangic,
  int gunSayisi, {
  String imsakSaat = '05:45',
}) {
  return List.generate(gunSayisi, (i) {
    final gun = baslangic.add(Duration(days: i));
    return {
      'date': '${_iso(gun)}T00:00:00.000Z',
      'times': {
        'imsak': imsakSaat,
        'gunes': '07:10',
        'ogle': '12:45',
        'ikindi': '15:25',
        'aksam': '17:50',
        'yatsi': '19:15',
      },
    };
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory geciciDizin;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PrayerService.debugResetCaches();
    geciciDizin = Directory.systemTemp.createTempSync('zikirmatik_paket_test_');
    PrayerService.debugPaketDiziniGetir = () async => geciciDizin;
  });

  tearDown(() {
    PrayerService.httpClient = http.Client();
    PrayerService.debugResetCaches();
    if (geciciDizin.existsSync()) {
      geciciDizin.deleteSync(recursive: true);
    }
  });

  test(
    'tr_{yil}.json.gz GitHub\'dan indirilir, atomik yazılır ve şehir değişiminde 0 ağ isteği atılır',
    () async {
      final simdi = DateTime(2026, 6, 15, 12);
      PrayerService.debugSunniSimdi = simdi;
      addTearDown(() => PrayerService.debugSunniSimdi = null);

      final paketBytes = _paketOlustur(
        yil: 2026,
        iller: {
          '9541': _gunSatirlari(simdi, 30, imsakSaat: '04:12'),
          '9206': _gunSatirlari(simdi, 30, imsakSaat: '04:05'),
        },
      );

      var agIstegi = 0;
      PrayerService.httpClient = MockClient((request) async {
        agIstegi++;
        if (request.url.host.contains('github.com') &&
            request.url.path.endsWith('/tr_2026.json.gz')) {
          return http.Response.bytes(paketBytes, 200);
        }
        return http.Response('unexpected', 500);
      });

      final istanbul = await PrayerService.fetchPrayerTimes('İSTANBUL');
      expect(istanbul['imsak'], '04:12');
      expect(istanbul['_timezone'], 'Europe/Istanbul');
      expect(agIstegi, 1);

      final hedefDosya = File(
        '${geciciDizin.path}${Platform.pathSeparator}tr_2026.json.gz',
      );
      final tmpDosya = File(
        '${geciciDizin.path}${Platform.pathSeparator}tr_2026.json.gz.tmp',
      );
      expect(hedefDosya.existsSync(), isTrue);
      expect(tmpDosya.existsSync(), isFalse);

      final ankara = await PrayerService.fetchPrayerTimes('ANKARA');
      expect(ankara['imsak'], '04:05');
      expect(agIstegi, 1);
    },
  );

  test(
    'Bozuk tr_{yil}.json.gz dosyası silinir ve imsakiyem/yearly yedeğine düşülür',
    () async {
      final simdi = DateTime(2026, 6, 15, 12);
      PrayerService.debugSunniSimdi = simdi;
      addTearDown(() => PrayerService.debugSunniSimdi = null);

      final bozukDosya = File(
        '${geciciDizin.path}${Platform.pathSeparator}tr_2026.json.gz',
      );
      bozukDosya.writeAsBytesSync(utf8.encode('bozuk-gzip-icerik'));
      expect(bozukDosya.existsSync(), isTrue);

      final cagrilanHostlar = <String>[];
      PrayerService.httpClient = MockClient((request) async {
        cagrilanHostlar.add(request.url.host);
        if (request.url.host.contains('github.com')) {
          return http.Response('not found', 404);
        }
        if (request.url.host.contains('imsakiyem.com')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'code': 200,
              'data': _imsakiyemGunleri(simdi, 15, imsakSaat: '04:22'),
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('hata', 500);
      });

      final sonuc = await PrayerService.fetchPrayerTimes('İSTANBUL');
      expect(sonuc['imsak'], '04:22');
      expect(bozukDosya.existsSync(), isFalse);
      expect(cagrilanHostlar, ['github.com', 'ezanvakti.imsakiyem.com']);
    },
  );

  test(
    'GitHub 404 veya TimeoutException durumunda imsakiyem/yearly yedeğine geçilir',
    () async {
      final simdi = DateTime(2026, 6, 15, 12);
      PrayerService.debugSunniSimdi = simdi;
      addTearDown(() => PrayerService.debugSunniSimdi = null);

      PrayerService.httpClient = MockClient((request) async {
        if (request.url.host.contains('github.com')) {
          throw TimeoutException('github timeout');
        }
        if (request.url.host.contains('imsakiyem.com')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'code': 200,
              'data': _imsakiyemGunleri(simdi, 15, imsakSaat: '04:33'),
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('hata', 500);
      });

      final sonuc = await PrayerService.fetchPrayerTimes('İSTANBUL');
      expect(sonuc['imsak'], '04:33');
    },
  );

  test(
    'Yeni yıl paketi doğrulandığında eski yıl paketi (tr_{yil-1}.json.gz) silinir',
    () async {
      final simdi = DateTime(2027, 1, 2, 12);
      PrayerService.debugSunniSimdi = simdi;
      addTearDown(() => PrayerService.debugSunniSimdi = null);

      final eskiDosya = File(
        '${geciciDizin.path}${Platform.pathSeparator}tr_2026.json.gz',
      );
      eskiDosya.writeAsBytesSync(
        _paketOlustur(
          yil: 2026,
          iller: {'9541': _gunSatirlari(DateTime(2026, 12, 31), 1)},
        ),
      );
      expect(eskiDosya.existsSync(), isTrue);

      final yeniPaket = _paketOlustur(
        yil: 2027,
        iller: {'9541': _gunSatirlari(simdi, 15, imsakSaat: '06:49')},
      );

      PrayerService.httpClient = MockClient((request) async {
        if (request.url.host.contains('github.com') &&
            request.url.path.endsWith('/tr_2027.json.gz')) {
          return http.Response.bytes(yeniPaket, 200);
        }
        return http.Response('not found', 404);
      });

      final sonuc = await PrayerService.fetchPrayerTimes('İSTANBUL');
      expect(sonuc['imsak'], '06:49');
      expect(eskiDosya.existsSync(), isFalse);
      expect(
        File(
          '${geciciDizin.path}${Platform.pathSeparator}tr_2027.json.gz',
        ).existsSync(),
        isTrue,
      );
    },
  );

  test(
    'Aralık son haftasında tr_{yil+1}.json.gz birleştirilirken mevcut yıl paketi silinmez',
    () async {
      final simdi = DateTime(2026, 12, 29, 12);
      PrayerService.debugSunniSimdi = simdi;
      addTearDown(() => PrayerService.debugSunniSimdi = null);

      final mevcutPaket = _paketOlustur(
        yil: 2026,
        iller: {'9541': _gunSatirlari(simdi, 3, imsakSaat: '06:50')},
      );
      final sonrakiPaket = _paketOlustur(
        yil: 2027,
        iller: {
          '9541': _gunSatirlari(DateTime(2027, 1, 1), 10, imsakSaat: '06:51'),
        },
      );

      PrayerService.httpClient = MockClient((request) async {
        if (request.url.path.endsWith('/tr_2026.json.gz')) {
          return http.Response.bytes(mevcutPaket, 200);
        }
        if (request.url.path.endsWith('/tr_2027.json.gz')) {
          return http.Response.bytes(sonrakiPaket, 200);
        }
        return http.Response('not found', 404);
      });

      final liste = await PrayerService.fetchMonthlyPrayerTimes('İSTANBUL');
      expect(liste.length, 13);
      expect(liste.first['iso'], '2026-12-29');
      expect(liste.last['iso'], '2027-01-10');

      expect(
        File(
          '${geciciDizin.path}${Platform.pathSeparator}tr_2026.json.gz',
        ).existsSync(),
        isTrue,
      );
      expect(
        File(
          '${geciciDizin.path}${Platform.pathSeparator}tr_2027.json.gz',
        ).existsSync(),
        isTrue,
      );
    },
  );

  test(
    'Geçerli tr_{yil}.json.gz içinde istenen ilceId yoksa dosya silinmeden API zincirine düşülür',
    () async {
      final simdi = DateTime(2026, 6, 15, 12);
      PrayerService.debugSunniSimdi = simdi;
      addTearDown(() => PrayerService.debugSunniSimdi = null);

      final dosya = File(
        '${geciciDizin.path}${Platform.pathSeparator}tr_2026.json.gz',
      );
      dosya.writeAsBytesSync(
        _paketOlustur(
          yil: 2026,
          iller: {'9206': _gunSatirlari(simdi, 10, imsakSaat: '04:05')},
        ),
      );

      final cagrilanHostlar = <String>[];
      PrayerService.httpClient = MockClient((request) async {
        cagrilanHostlar.add(request.url.host);
        if (request.url.host.contains('imsakiyem.com')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'code': 200,
              'data': _imsakiyemGunleri(simdi, 10, imsakSaat: '04:19'),
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('hata', 500);
      });

      final sonuc = await PrayerService.fetchPrayerTimes('İSTANBUL');
      expect(sonuc['imsak'], '04:19');
      expect(dosya.existsSync(), isTrue);
      expect(cagrilanHostlar, ['ezanvakti.imsakiyem.com']);
    },
  );

  test(
    'Aynı yıl paketini eşzamanlı isteyen iki farklı ilçe tek indirmeyi paylaşır ve kendi vakitlerini alır',
    () async {
      final simdi = DateTime(2026, 6, 15, 12);
      PrayerService.debugSunniSimdi = simdi;
      addTearDown(() => PrayerService.debugSunniSimdi = null);

      final paketBytes = _paketOlustur(
        yil: 2026,
        iller: {
          '9541': _gunSatirlari(simdi, 10, imsakSaat: '04:12'),
          '9206': _gunSatirlari(simdi, 10, imsakSaat: '04:05'),
        },
      );

      var agIstegi = 0;
      final indirmeKilidi = Completer<void>();
      PrayerService.httpClient = MockClient((request) async {
        agIstegi++;
        if (request.url.host.contains('github.com') &&
            request.url.path.endsWith('/tr_2026.json.gz')) {
          await indirmeKilidi.future;
          return http.Response.bytes(paketBytes, 200);
        }
        return http.Response('unexpected', 500);
      });

      final istanbulFuture = PrayerService.fetchPrayerTimes('İSTANBUL');
      final ankaraFuture = PrayerService.fetchPrayerTimes('ANKARA');
      await Future<void>.delayed(Duration.zero);
      indirmeKilidi.complete();

      final sonuclar = await Future.wait([istanbulFuture, ankaraFuture]);
      expect(agIstegi, 1);
      expect(sonuclar[0]['imsak'], '04:12');
      expect(sonuclar[1]['imsak'], '04:05');
    },
  );

  test(
    'Yıl sonu geçiş satırları (2026-12-26..2027-01-04) içeren tr_2026.json.gz dosyası silinmeden okunur',
    () async {
      final simdi = DateTime(2026, 12, 26, 12);
      PrayerService.debugSunniSimdi = simdi;
      addTearDown(() => PrayerService.debugSunniSimdi = null);

      final dosya = File(
        '${geciciDizin.path}${Platform.pathSeparator}tr_2026.json.gz',
      );
      dosya.writeAsBytesSync(
        _paketOlustur(
          yil: 2026,
          iller: {'9541': _gunSatirlari(simdi, 10, imsakSaat: '06:50')},
        ),
      );

      var agIstegi = 0;
      PrayerService.httpClient = MockClient((request) async {
        agIstegi++;
        return http.Response('unexpected', 500);
      });

      final liste = await PrayerService.fetchMonthlyPrayerTimes('İSTANBUL');
      expect(liste.length, 10);
      expect(liste.first['iso'], '2026-12-26');
      expect(liste.last['iso'], '2027-01-04');
      expect(dosya.existsSync(), isTrue);
      expect(agIstegi, 0);
    },
  );

  test(
    'Tüm satırları sonraki yıl Ocak ayına ait tr_2026.json.gz dosyası geçersiz sayılıp silinir',
    () async {
      final simdi = DateTime(2026, 12, 26, 12);
      PrayerService.debugSunniSimdi = simdi;
      addTearDown(() => PrayerService.debugSunniSimdi = null);

      final dosya = File(
        '${geciciDizin.path}${Platform.pathSeparator}tr_2026.json.gz',
      );
      dosya.writeAsBytesSync(
        _paketOlustur(
          yil: 2026,
          iller: {
            '9541': _gunSatirlari(
              DateTime(2027, 1, 1),
              5,
              imsakSaat: '06:51',
            ),
          },
        ),
      );

      final cagrilanHostlar = <String>[];
      PrayerService.httpClient = MockClient((request) async {
        cagrilanHostlar.add(request.url.host);
        if (request.url.host.contains('github.com')) {
          return http.Response('not found', 404);
        }
        if (request.url.host.contains('imsakiyem.com')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'code': 200,
              'data': _imsakiyemGunleri(simdi, 10, imsakSaat: '06:48'),
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('hata', 500);
      });

      final sonuc = await PrayerService.fetchPrayerTimes('İSTANBUL');
      expect(sonuc['imsak'], '06:48');
      expect(dosya.existsSync(), isFalse);
      expect(cagrilanHostlar, ['github.com', 'ezanvakti.imsakiyem.com']);
    },
  );
}
