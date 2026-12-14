import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/guncelleme_servisi.dart';

http.Response _jsonYanit(Object govde) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(govde)),
    200,
    headers: const {'content-type': 'application/json; charset=utf-8'},
  );
}

Map<String, Object> _surumGovdesi(
  String etiket, {
  List<Map<String, Object>>? assets,
}) {
  return {
    'tag_name': etiket,
    'assets':
        assets ??
        [
          {
            'name': 'Zikirmatik-$etiket.apk',
            'browser_download_url':
                'https://github.com/yunsemrd/Zikirmatik/releases/download/'
                '$etiket/Zikirmatik-$etiket.apk',
          },
        ],
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    GuncellemeServisi.debugReset();
  });

  group('Semantik sürüm karşılaştırma', () {
    test('major.minor.patch sıralamasını doğru yapar', () {
      expect(surumKarsilastir('1.3.46', '1.3.45'), greaterThan(0));
      expect(surumKarsilastir('1.3.45', '1.3.46'), lessThan(0));
      expect(surumKarsilastir('1.3.45', 'v1.3.45'), 0);
      expect(surumKarsilastir('1.4.0', '1.3.99'), greaterThan(0));
      expect(surumKarsilastir('2.0.0', '1.99.99'), greaterThan(0));
      expect(surumKarsilastir('1.3.45+51', '1.3.45'), 0);
      expect(dahaYeniSurumMu('1.3.45', '1.3.46'), isTrue);
      expect(dahaYeniSurumMu('1.3.45', '1.3.45'), isFalse);
      expect(dahaYeniSurumMu('1.3.45', '1.3.44'), isFalse);
    });

    test('geçersiz veya eksik sürümler sessizce reddedilir', () {
      expect(Surum.ayristir('1.3'), isNull);
      expect(Surum.ayristir('v1.x.3'), isNull);
      expect(Surum.ayristir(''), isNull);
      expect(surumKarsilastir('bozuk', '1.3.45'), 0);
      expect(dahaYeniSurumMu('1.3.45', 'bozuk'), isFalse);
    });
  });

  group('APK seçimi', () {
    test('assets içindeki ilk .apk dosyasının indirme adresini seçer', () {
      final url = GuncellemeServisi.apkUrlSec([
        {
          'name': 'Zikirmatik-1.3.46.aab',
          'browser_download_url': 'https://example.com/app.aab',
        },
        {
          'name': 'Zikirmatik-1.3.46.apk',
          'browser_download_url': 'https://example.com/app.apk',
        },
        {
          'name': 'baska.apk',
          'browser_download_url': 'https://example.com/baska.apk',
        },
      ]);

      expect(url, 'https://example.com/app.apk');
    });

    test('büyük harfli .APK uzantısını ve adı boş assetleri destekler', () {
      final url = GuncellemeServisi.apkUrlSec([
        {
          'name': '',
          'browser_download_url': 'https://example.com/Zikirmatik.APK',
        },
      ]);

      expect(url, 'https://example.com/Zikirmatik.APK');
    });

    test('APK yoksa null döner', () {
      expect(
        GuncellemeServisi.apkUrlSec([
          {
            'name': 'kaynak.zip',
            'browser_download_url': 'https://example.com/kaynak.zip',
          },
        ]),
        isNull,
      );
      expect(GuncellemeServisi.apkUrlSec(null), isNull);
    });
  });

  group('GitHub Releases kontrolü ve 24 saat önbelleği', () {
    test(
      'yeni sürüm + apk varsa bilgi döner, 24 saat içinde ağa çıkmaz',
      () async {
        var cagri = 0;
        final client = MockClient((istek) async {
          cagri++;
          expect(istek.url.toString(), GuncellemeServisi.repoUrl);
          expect(istek.headers['User-Agent'], 'Zikirmatik');
          return _jsonYanit(_surumGovdesi('v1.3.46'));
        });

        var simdi = DateTime(2026, 12, 9, 12);
        final servis = GuncellemeServisi(client: client, saat: () => simdi);

        final ilk = await servis.kontrolEt(mevcutSurum: '1.3.45');
        expect(ilk, isNotNull);
        expect(ilk!.surum, '1.3.46');
        expect(ilk.apkUrl, endsWith('.apk'));
        expect(cagri, 1);

        final onbellek = await servis.kontrolEt(mevcutSurum: '1.3.45');
        expect(onbellek, ilk);
        expect(cagri, 1, reason: '24 saat dolmadan tekrar istek atılmamalı');

        simdi = simdi.add(const Duration(hours: 25));
        final yeniden = await servis.kontrolEt(mevcutSurum: '1.3.45');
        expect(yeniden, isNotNull);
        expect(cagri, 2, reason: '24 saat sonra yeniden kontrol edilmeli');
      },
    );

    test('mevcut sürüm yeni değilse güncelleme sayılmaz', () async {
      final client = MockClient(
        (_) async => _jsonYanit(_surumGovdesi('v1.3.45')),
      );
      final servis = GuncellemeServisi(
        client: client,
        saat: () => DateTime(2026, 12, 9, 12),
      );

      expect(await servis.kontrolEt(mevcutSurum: '1.3.45'), isNull);
      expect(await servis.kontrolEt(mevcutSurum: '1.3.46'), isNull);
    });

    test('apk asseti yoksa güncelleme yoktur ve önbellek temizlenir', () async {
      final client = MockClient(
        (_) async => _jsonYanit(
          _surumGovdesi(
            'v1.3.46',
            assets: [
              {
                'name': 'kaynak.zip',
                'browser_download_url': 'https://example.com/kaynak.zip',
              },
            ],
          ),
        ),
      );
      final servis = GuncellemeServisi(
        client: client,
        saat: () => DateTime(2026, 12, 9, 12),
      );

      expect(await servis.kontrolEt(mevcutSurum: '1.3.45'), isNull);
    });

    test(
      'internet hatasında sessizce null döner ve denemeyi önbelleğe alır',
      () async {
        var cagri = 0;
        final client = MockClient((_) async {
          cagri++;
          throw const SocketException('internet yok');
        });
        final servis = GuncellemeServisi(
          client: client,
          saat: () => DateTime(2026, 12, 9, 12),
        );

        expect(await servis.kontrolEt(mevcutSurum: '1.3.45'), isNull);
        expect(cagri, 1);

        expect(await servis.kontrolEt(mevcutSurum: '1.3.45'), isNull);
        expect(
          cagri,
          1,
          reason: 'başarısız deneme de 24 saat önbelleğe alınmalı',
        );
      },
    );

    test('HTTP 500 yanıtı sessizce yok sayılır', () async {
      final client = MockClient(
        (_) async => http.Response('sunucu hatası', 500),
      );
      final servis = GuncellemeServisi(
        client: client,
        saat: () => DateTime(2026, 12, 9, 12),
      );

      expect(await servis.kontrolEt(mevcutSurum: '1.3.45'), isNull);
    });
  });

  group('APK indirme akışı', () {
    test('parçaları dosyaya yazar ve ilerlemeyi bildirir', () async {
      final klasor = await Directory.systemTemp.createTemp('zikirmatik_apk_');
      addTearDown(() => klasor.delete(recursive: true));
      final dosya = File('${klasor.path}/zikirmatik_update.apk');
      final kontrol = StreamController<List<int>>();

      final client = MockClient.streaming((istek, govde) async {
        return http.StreamedResponse(kontrol.stream, 200, contentLength: 4);
      });

      final indirme = GuncellemeIndirme(
        url: 'https://example.com/app.apk',
        hedefDosya: dosya,
        client: client,
      );
      final ilerlemeler = <double>[];
      final bitis = indirme.basla(ilerleme: ilerlemeler.add);

      kontrol.add([1, 2]);
      kontrol.add([3, 4]);
      await kontrol.close();
      await bitis;

      expect(await dosya.readAsBytes(), [1, 2, 3, 4]);
      expect(ilerlemeler.first, closeTo(0.5, 0.001));
      expect(ilerlemeler.last, 1.0);
    });

    test('iptal edilince akış durur ve yarım dosya silinir', () async {
      final klasor = await Directory.systemTemp.createTemp('zikirmatik_apk_');
      addTearDown(() => klasor.delete(recursive: true));
      final dosya = File('${klasor.path}/zikirmatik_update.apk');
      final kontrol = StreamController<List<int>>();

      final client = MockClient.streaming((istek, govde) async {
        return http.StreamedResponse(kontrol.stream, 200, contentLength: 1000);
      });

      final indirme = GuncellemeIndirme(
        url: 'https://example.com/app.apk',
        hedefDosya: dosya,
        client: client,
      );
      final ilkParca = Completer<void>();
      final bitis = indirme
          .basla(
            ilerleme: (_) {
              if (!ilkParca.isCompleted) ilkParca.complete();
            },
          )
          .then<void>((_) {}, onError: (_) {});

      kontrol.add(List<int>.filled(100, 1));
      await ilkParca.future;
      expect(await dosya.exists(), isTrue);

      await indirme.iptalEt();
      await bitis;
      await kontrol.close();

      expect(await dosya.exists(), isFalse);
    });

    test(
      'yanıt beklenirken iptal edilince açık akışı drain etmeden GuncellemeIptal fırlatır',
      () async {
        final klasor = await Directory.systemTemp.createTemp('zikirmatik_apk_');
        addTearDown(() => klasor.delete(recursive: true));
        final dosya = File('${klasor.path}/zikirmatik_update.apk');
        var akisIptalEdildi = false;
        final kontrol = StreamController<List<int>>(
          onCancel: () {
            akisIptalEdildi = true;
          },
        );
        final yanitHazir = Completer<http.StreamedResponse>();

        final client = MockClient.streaming((istek, govde) {
          return yanitHazir.future;
        });

        final indirme = GuncellemeIndirme(
          url: 'https://example.com/app.apk',
          hedefDosya: dosya,
          client: client,
        );

        final sonucFuture = expectLater(
          indirme.basla(ilerleme: (_) {}),
          throwsA(isA<GuncellemeIptal>()),
        );

        await Future<void>.delayed(Duration.zero);
        await indirme.iptalEt();
        yanitHazir.complete(
          http.StreamedResponse(kontrol.stream, 200, contentLength: 100),
        );

        await sonucFuture;
        expect(akisIptalEdildi, isTrue);
        expect(await dosya.exists(), isFalse);
      },
    );

    test(
      'parça gelmeden duraksayan akış TimeoutException fırlatır ve dosyayı temizler',
      () async {
        final klasor = await Directory.systemTemp.createTemp('zikirmatik_apk_');
        addTearDown(() => klasor.delete(recursive: true));
        final dosya = File('${klasor.path}/zikirmatik_update.apk');
        final kontrol = StreamController<List<int>>();
        addTearDown(() async {
          if (!kontrol.isClosed) await kontrol.close();
        });

        final client = MockClient.streaming((istek, govde) async {
          return http.StreamedResponse(kontrol.stream, 200, contentLength: 100);
        });

        final indirme = GuncellemeIndirme(
          url: 'https://example.com/app.apk',
          hedefDosya: dosya,
          client: client,
          zamanAsimi: const Duration(milliseconds: 50),
        );

        await expectLater(
          indirme.basla(ilerleme: (_) {}),
          throwsA(isA<TimeoutException>()),
        );
        expect(await dosya.exists(), isFalse);
      },
    );
  });
}
