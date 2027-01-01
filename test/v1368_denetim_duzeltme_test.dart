import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:zikirmatik/hicri_takvim.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_ar.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_en.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_takip_servisi.dart';
import 'package:zikirmatik/kamu_spotu_page.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/notification_service.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/qibla_page.dart';
import 'package:zikirmatik/quran_sureler.dart';
import 'package:zikirmatik/sonraki_vakit.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/vakit_bildirim_metni.dart';
import 'package:zikirmatik/widgets/app_drawer.dart';
import 'package:zikirmatik/widgets/app_drawer_host.dart';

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
    KamuSpotuTakipServisi.debugReset();
    PrayerService.debugResetCaches();
    await StorageService.init();
    await KamuSpotuTakipServisi.init();
    LanguageManager.init('tr');
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
  });

  tearDown(() {
    PrayerService.httpClient = http.Client();
    PrayerService.debugResetCaches();
    StorageService.debugReset();
    KamuSpotuTakipServisi.debugReset();
    LanguageManager.init('tr');
    tz.setLocalLocation(oncekiKonum);
  });

  group('K-04 resmi Ramazan dönemleri 1449-1451', () {
    test('resmiRamazanDonemi ve hicri/miladi dönüşümleri tutarlıdır', () {
      final beklenen = <(int, DateTime, int)>[
        (1449, DateTime(2028, 1, 28), 29),
        (1450, DateTime(2029, 1, 16), 29),
        (1451, DateTime(2030, 1, 5), 30),
      ];

      for (final (yil, baslangic, gunSayisi) in beklenen) {
        final donem = resmiRamazanDonemi(yil);
        expect(donem, isNotNull, reason: 'Hicri $yil bulunamadı');
        expect(donem!.baslangic, baslangic);
        expect(donem.gunSayisi, gunSayisi);

        final ilkGun = HicriTarih(gun: 1, ay: 9, yil: yil);
        expect(hicriTariheCevir(baslangic).metin, ilkGun.metin);
        expect(miladiTariheCevir(ilkGun), baslangic);

        final sonMiladi = DateTime(
          baslangic.year,
          baslangic.month,
          baslangic.day + gunSayisi - 1,
        );
        final sonGun = HicriTarih(gun: gunSayisi, ay: 9, yil: yil);
        expect(hicriTariheCevir(sonMiladi).metin, sonGun.metin);
        expect(miladiTariheCevir(sonGun), sonMiladi);

        final bayram = HicriTarih(gun: 1, ay: 10, yil: yil);
        expect(hicriTariheCevir(donem.bayram).metin, bayram.metin);
        expect(miladiTariheCevir(bayram), donem.bayram);
      }
    });
  });

  group('K-05 ve Y-06 StorageService tip ve JSON güvenliği', () {
    test('yanlış türdeki SharedPreferences değerlerinde senkron okuyucular çökmez', () async {
      SharedPreferences.setMockInitialValues({
        'Zikir Sayisi': 'bozuk',
        'zikir tipi': 42,
        'secili sehir': true,
        'uygulama_dili': <String>['tr'],
        'kapali_vakitler': 99,
        'sessiz_saatler': 'evet',
        'sessiz_baslangic': 'gece',
        'sessiz_bitis': false,
        'resmi_hicri_tarih': 123,
        'zikir_sayaclari': 456,
      });
      StorageService.debugReset();
      await StorageService.init();

      expect(() => StorageService.loadAllSync(), returnsNormally);
      expect(StorageService.loadAllSync()['counter'], 0);
      expect(StorageService.loadAllSync()['zikir'], 'subhanallah');
      expect(StorageService.loadAllSync()['city'], StorageService.varsayilanSehir);
      expect(StorageService.kapaliVakitlerSync(), isEmpty);
      expect(StorageService.sessizSaatlerAcik(), isFalse);
      expect(
        StorageService.sessizBaslangicDakika(),
        StorageService.varsayilanSessizBaslangic,
      );
      expect(
        StorageService.sessizBitisDakika(),
        StorageService.varsayilanSessizBitis,
      );
      expect(StorageService.resmiHicri(), isNull);
      expect(StorageService.zikirSayaclariSync(), isEmpty);
    });

    test('JSON içinde 1e309 (Infinity) zikir sayacı güvenle yoksayılır', () async {
      SharedPreferences.setMockInitialValues({
        'zikir_sayaclari': '{"subhanallah":12,"elhamdulillah":1e309,"allahu ekber":7}',
      });
      StorageService.debugReset();
      await StorageService.init();

      final sayaclar = StorageService.zikirSayaclariSync();
      expect(sayaclar['subhanallah'], 12);
      expect(sayaclar['allahu ekber'], 7);
      expect(sayaclar.containsKey('elhamdulillah'), isFalse);
    });
  });

  group('K-06 sonrakiVakitHesapla saat dilimi ve DST geçişi', () {
    test('tz.TZDateTime ve DateTime.utc ile Europe/Berlin DST geri dönüşünde doğru oluşumu seçer', () {
      final berlin = tz.getLocation('Europe/Berlin');
      const vakitler = <String, dynamic>{
        '_timezone': 'Europe/Berlin',
        'Fajr': '02:30',
        'Sunrise': '07:00',
        'Dhuhr': '12:00',
        'Asr': '14:30',
        'Maghrib': '17:00',
        'Isha': '18:30',
      };

      final ilkGecisOncesi = tz.TZDateTime.utc(2026, 10, 25, 0, 15);
      final sonraki1 = sonrakiVakitHesapla(vakitler, ilkGecisOncesi);
      expect(sonraki1, isNotNull);
      expect(sonraki1!.index, 0);
      expect(sonraki1.zaman, isA<tz.TZDateTime>());
      expect(sonraki1.zaman.hour, 2);
      expect(sonraki1.zaman.minute, 30);
      expect(
        sonraki1.zaman.toUtc(),
        DateTime.utc(2026, 10, 25, 0, 30),
      );

      final ikinciGecisOncesi = DateTime.utc(2026, 10, 25, 0, 45);
      final sonraki2 = sonrakiVakitHesapla(vakitler, ikinciGecisOncesi);
      expect(sonraki2, isNotNull);
      expect(sonraki2!.index, 0);
      expect(sonraki2.zaman, isA<tz.TZDateTime>());
      final tz2 = sonraki2.zaman as tz.TZDateTime;
      expect(tz2.location.name, 'Europe/Berlin');
      expect(tz2.hour, 2);
      expect(tz2.minute, 30);
      expect(tz2.timeZoneOffset, const Duration(hours: 1));
      expect(tz2.toUtc(), DateTime.utc(2026, 10, 25, 1, 30));

      final ilkGecisTz = tz.TZDateTime.from(
        DateTime.utc(2026, 10, 25, 0, 15),
        berlin,
      );
      final sonraki3 = sonrakiVakitHesapla(vakitler, ilkGecisTz);
      expect(sonraki3, isNotNull);
      expect(sonraki3!.index, 0);
      expect(sonraki3.zaman.toUtc(), DateTime.utc(2026, 10, 25, 0, 30));
    });
  });

  group('K-08 ve Y-12 AppDrawerHost ve AppDrawer RTL yerleşimi', () {
    testWidgets('RTL dilinde AppDrawerHost çekmeceyi sağ kenarda açar ve AppDrawer tek chevron gösterir', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await LanguageManager.setLanguage('ar');
      final hostKey = GlobalKey<AppDrawerHostState>();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: AppDrawerHost(
                key: hostKey,
                drawer: AppDrawer(
                  seciliSehir: 'İSTANBUL',
                  hicriTarih: '15 رمضان 1447',
                  onSehirSec: () {},
                  onAyarlar: () {},
                  onKapat: () => hostKey.currentState?.closeDrawer(),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      hostKey.currentState!.openDrawer();
      await tester.pumpAndSettle();

      final drawerRect = tester.getRect(find.byType(Drawer));
      expect(drawerRect.right, closeTo(800.0, 1.0));
      expect(drawerRect.left, greaterThan(0.0));

      final chevronCount = find.byIcon(Icons.chevron_right_rounded).evaluate().length;
      expect(chevronCount, greaterThan(0));
      expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);
    });
  });

  group('K-03 çok günlük bildirim planı ufku', () {
    test('maksGun 14 gün planlar ve 14 üzerini 14 ile sınırlar', () {
      final istanbul = tz.getLocation('Europe/Istanbul');
      final simdi = tz.TZDateTime(istanbul, 2026, 6, 1, 4, 0);
      final gunler = List<Map<String, dynamic>>.generate(20, (g) {
        final tarih = DateTime(2026, 6, 1 + g);
        final iso =
            '${tarih.year}-${tarih.month.toString().padLeft(2, '0')}-${tarih.day.toString().padLeft(2, '0')}';
        return {
          'iso': iso,
          'Fajr': '04:00',
          'Sunrise': '05:30',
          'Dhuhr': '13:00',
          'Asr': '17:00',
          'Maghrib': '20:30',
          'Isha': '22:00',
        };
      });

      final plan14 = NotificationService.cokGunlukBildirimPlaniniHesapla(
        gunler,
        konum: istanbul,
        konumSimdi: simdi,
        simdi: simdi,
        maksGun: 14,
      );
      final plan30 = NotificationService.cokGunlukBildirimPlaniniHesapla(
        gunler,
        konum: istanbul,
        konumSimdi: simdi,
        simdi: simdi,
        maksGun: 30,
      );

      final gunSayisi14 = plan14.alarmlar
          .map((a) => '${a.zaman.year}-${a.zaman.month}-${a.zaman.day}')
          .toSet()
          .length;
      final gunSayisi30 = plan30.alarmlar
          .map((a) => '${a.zaman.year}-${a.zaman.month}-${a.zaman.day}')
          .toSet()
          .length;

      expect(gunSayisi14, 14);
      expect(gunSayisi30, 14);
    });
  });

  group('Y-01, O-31 ve D-16 PrayerService güvenlik kontrolleri', () {
    test('aşırı büyük json.gz akışı tamamen tamponlanmadan reddedilir', () async {
      final gecici = Directory.systemTemp.createTempSync('paket_y01_');
      addTearDown(() {
        if (gecici.existsSync()) gecici.deleteSync(recursive: true);
      });
      PrayerService.debugPaketDiziniGetir = () async => gecici;
      PrayerService.debugSunniSimdi = DateTime(2026, 6, 15, 12, 0);

      var uretilenBayt = 0;
      var iptalEdildi = false;
      PrayerService.httpClient = MockClient.streaming((request, _) async {
        if (request.url.host.contains('github.com')) {
          late final StreamController<List<int>> controller;
          controller = StreamController<List<int>>(
            onListen: () {
              final parca = List<int>.filled(1024 * 1024, 0);
              for (var i = 0; i < 20; i++) {
                if (controller.isClosed) break;
                uretilenBayt += parca.length;
                controller.add(parca);
              }
              if (!controller.isClosed) {
                controller.close();
              }
            },
            onCancel: () {
              iptalEdildi = true;
            },
          );
          return http.StreamedResponse(controller.stream, 200);
        }
        return http.StreamedResponse(const Stream.empty(), 500);
      });

      await expectLater(
        PrayerService.fetchMonthlyPrayerTimes('İSTANBUL', force: true),
        throwsA(isA<Exception>()),
      );
      expect(iptalEdildi || uretilenBayt < 20 * 1024 * 1024, isTrue);
    });

    test('imsakiyem success: "false" ve success: null yanıtlarını reddeder', () async {
      PrayerService.debugSunniSimdi = DateTime(2026, 6, 15, 12, 0);
      for (final successDegeri in <Object?>['false', null]) {
        PrayerService.debugResetCaches();
        PrayerService.debugSunniSimdi = DateTime(2026, 6, 15, 12, 0);
        final hostlar = <String>[];

        PrayerService.httpClient = MockClient((request) async {
          hostlar.add(request.url.host);
          if (request.url.host.contains('imsakiyem.com')) {
            return http.Response(
              jsonEncode({
                'success': successDegeri,
                'code': 200,
                'data': [
                  {
                    'date': '2026-06-15T00:00:00.000Z',
                    'times': {
                      'imsak': '04:00',
                      'gunes': '05:30',
                      'ogle': '13:00',
                      'ikindi': '17:00',
                      'aksam': '20:30',
                      'yatsi': '22:00',
                    },
                  },
                ],
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('err', 500);
        });

        await expectLater(
          PrayerService.fetchMonthlyPrayerTimes('İSTANBUL', force: true),
          throwsA(isA<Exception>()),
          reason: 'success=$successDegeri reddedilmeli',
        );
        expect(hostlar.any((h) => h.contains('emushaf.net')), isTrue);
      }
    });

    test('geçersiz vakit paketi yılı (2019) reddedilir ve github isteği atılmaz', () async {
      PrayerService.debugSunniSimdi = DateTime(2019, 12, 31, 12, 0);
      final hostlar = <String>[];
      PrayerService.httpClient = MockClient((request) async {
        hostlar.add(request.url.host);
        return http.Response('err', 500);
      });

      await expectLater(
        PrayerService.fetchMonthlyPrayerTimes('İSTANBUL', force: true),
        throwsA(isA<Exception>()),
      );
      expect(hostlar.contains('github.com'), isFalse);
    });
  });

  group('Y-03 pusulaYonuVeModHesapla histerezis', () {
    test('0.30 ustunde Y moduna girer, 0.20 altinda cikar ve [0.20, 0.30] araliginda kararli kalir', () {
      final giris = pusulaYonuVeModHesapla(
        ax: 0,
        ay: 9.5,
        az: 3.1225,
        mx: 0,
        my: 0,
        mz: -40,
        yEkseniModu: false,
      );
      expect(giris.yEkseniModu, isTrue);

      final araKapali = pusulaYonuVeModHesapla(
        ax: 0,
        ay: 9.682458,
        az: 2.5,
        mx: 0,
        my: 40,
        mz: 0,
        yEkseniModu: false,
      );
      expect(araKapali.yEkseniModu, isFalse);

      final araAcik = pusulaYonuVeModHesapla(
        ax: 0,
        ay: 9.682458,
        az: 2.5,
        mx: 0,
        my: 0,
        mz: -40,
        yEkseniModu: true,
      );
      expect(araAcik.yEkseniModu, isTrue);

      final cikis = pusulaYonuVeModHesapla(
        ax: 0,
        ay: 9.85,
        az: 1.7255,
        mx: 0,
        my: 40,
        mz: 0,
        yEkseniModu: true,
      );
      expect(cikis.yEkseniModu, isFalse);
    });
  });

  group('Y-04 KamuSpotu sayı ayrıştırma', () {
    testWidgets('10.5.0 reddedilir ve 12٫500 değeri 12.5 olarak çözülür', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      Future<double?> maliyetGirVeKaydet(String metin) async {
        SharedPreferences.setMockInitialValues({});
        StorageService.debugReset();
        await StorageService.init();
        KamuSpotuTakipServisi.debugReset();
        await KamuSpotuTakipServisi.init();

        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            theme: AppTheme.dark,
            home: const KamuSpotuPage(),
          ),
        );
        await tester.pumpAndSettle();

        final kart = find.byKey(const Key('kamu_spotu_karti_sigara'));
        final dikeyScroll = find.byWidgetPredicate(
          (w) => w is Scrollable && w.axis == Axis.vertical,
        );
        await tester.scrollUntilVisible(kart, 250, scrollable: dikeyScroll.first);
        await tester.tap(kart);
        await tester.pumpAndSettle();

        final input = find.byKey(const Key('kamu_spotu_maliyet_input_sigara'));
        await tester.enterText(input, metin);
        await tester.pump();

        final buton = find.byKey(const Key('kamu_spotu_takip_baslat_sigara'));
        await tester.ensureVisible(buton);
        await tester.tap(buton);
        await tester.pumpAndSettle();

        final sonuc = KamuSpotuTakipServisi.takipBul('sigara')?.gunlukMaliyet;
        Navigator.of(tester.element(find.byType(KamuSpotuPage))).pop();
        await tester.pumpAndSettle();
        return sonuc;
      }

      expect(await maliyetGirVeKaydet('10.5.0'), 0.0);
      expect(await maliyetGirVeKaydet('12\u066B500'), 12.5);
    });
  });

  group('Y-26, Y-27..Y-29, O-43..O-46, D-01, D-26 metin ve yerelleştirme düzeltmeleri', () {
    test('vakitBildirimGovdesi saati LRI/PDI ile sarar', () {
      LanguageManager.init('ar');
      final govde = vakitBildirimGovdesi(2, '12:34');
      expect(govde, contains('\u206612:34\u2069'));
    });

    test('EN ve AR kamu spotu içerik düzeltmeleri', () {
      for (final icerik in kamuSpotuIcerikEn.values) {
        final tum = '${icerik.neden}\n${icerik.adimlar.join('\n')}\n${icerik.destekHatti}';
        expect(tum.contains('ALO 171'), isFalse);
        expect(tum.contains('YEDAM 115'), isFalse);
        expect(tum.contains('Türkiye'), isFalse);
      }

      final arMadde = kamuSpotuIcerikAr['madde']!;
      expect(arMadde.adimlar.join('\n'), contains('112'));
    });

    test('translations ve quran_sureler düzeltmeleri', () {
      expect(dilSozlugu['fa']?['kerahat_aksam'], 'کراهت غروب');
      expect(dilSozlugu['it']?['v_gunes'], 'Sorgere del sole');
      expect(dilSozlugu['sq']?['v_geldi'], contains(': {vakit}'));
      expect(dilSozlugu['bs']?['v_geldi'], contains(': {vakit}'));
      expect(dilSozlugu['ru']?['v_geldi'], contains(': {vakit}'));
      expect(dilSozlugu['az']?['hicri_ay_8'], 'Şəban');
      expect(dilSozlugu['bs']?['bildirim_gunes'], contains('jutarnji kerahet'));
      expect(dilSozlugu['nl']?['cuma_bildirim_metni'], contains('Mogen je gebeden'));
      expect(kuranSureAdlari['İnfitar']?['ar'], 'الانفطار');
      expect(kuranSureAdlari['İnşikak']?['ar'], 'الانشقاق');
    });
  });

  group('O-41 Android yedekleme kuralları', () {
    test('AndroidManifest ve XML kuralları file alanını dışlar', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('android:fullBackupContent="@xml/backup_rules"'));
      expect(manifest, contains('android:dataExtractionRules="@xml/data_extraction_rules"'));

      final backupRules = File('android/app/src/main/res/xml/backup_rules.xml');
      final extractionRules = File('android/app/src/main/res/xml/data_extraction_rules.xml');
      expect(backupRules.existsSync(), isTrue);
      expect(extractionRules.existsSync(), isTrue);
      expect(backupRules.readAsStringSync(), contains('domain="file"'));
      expect(extractionRules.readAsStringSync(), contains('domain="file"'));
    });
  });

  group('O-20 bozuk baslangicZamani korunması', () {
    test('başka bir spot güncellenirken bozuk kayıt silinmez', () async {
      final hamBozuk = {
        'sigara': {
          'baslangicZamani': 'bozuk-tarih',
          'gunlukMaliyet': 50.0,
        },
      };
      SharedPreferences.setMockInitialValues({
        'kamu_spotu_birakma_takibi': jsonEncode(hamBozuk),
      });
      KamuSpotuTakipServisi.debugReset();
      await KamuSpotuTakipServisi.init();

      expect(KamuSpotuTakipServisi.takipBul('sigara'), isNull);

      await KamuSpotuTakipServisi.takipBaslat('alkol', gunlukMaliyet: 80);

      final prefs = await SharedPreferences.getInstance();
      final kaydedilen = jsonDecode(
        prefs.getString('kamu_spotu_birakma_takibi')!,
      ) as Map<String, dynamic>;

      expect(kaydedilen['sigara'], equals(hamBozuk['sigara']));
      expect(kaydedilen.containsKey('alkol'), isTrue);
    });
  });
}
