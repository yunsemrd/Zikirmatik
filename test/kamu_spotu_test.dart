import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_en.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_model.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_service.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_takip_servisi.dart';
import 'package:zikirmatik/kamu_spotu_page.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/app_drawer.dart';

Future<void> _dikeyKaydirVeBul(WidgetTester tester, Finder hedef) async {
  if (hedef.evaluate().isEmpty) {
    final dikeyScrollable = find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .last;
    await tester.scrollUntilVisible(
      hedef,
      200,
      scrollable: dikeyScrollable,
    );
  }
  await tester.ensureVisible(hedef);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    KamuSpotuTakipServisi.debugReset();
    await StorageService.init();
    await KamuSpotuTakipServisi.init();
    LanguageManager.init('tr');
  });

  group('KamuSpotu veri bütünlüğü ve servis testleri', () {
    test('18 spot meta ve TR/EN içerikleri eksiksizdir', () {
      const beklenenIdler = [
        'sigara',
        'alkol',
        'madde',
        'kumar',
        'ekran',
        'zararli_gida',
        'saglik',
        'israf',
        'cevre',
        'giybet',
        'ofke',
        'emanet_soz',
        'mahremiyet',
        'anne_baba',
        'kul_hakki',
        'faiz_borc',
        'komsu_hakki',
        'is_ahlaki',
      ];

      expect(kamuSpotuMetaListesi.length, 18);
      expect(
        kamuSpotuMetaListesi.map((m) => m.id).toList(),
        containsAll(beklenenIdler),
      );

      final tumSpotlar = KamuSpotuService.tumu;
      expect(tumSpotlar.length, 18);

      for (final meta in kamuSpotuMetaListesi) {
        expect(
          kamuSpotuIcerikEn.containsKey(meta.id),
          isTrue,
          reason: '${meta.id} için kamuSpotuIcerikEn kaydı bulunmalı',
        );
      }

      for (final spot in tumSpotlar) {
        for (final dil in ['tr', 'en']) {
          final icerik = spot.icerik(dil);
          expect(
            icerik.baslik.trim(),
            isNotEmpty,
            reason: '${spot.id} [$dil] baslik boş olmamalı',
          );
          expect(
            icerik.slogan.trim(),
            isNotEmpty,
            reason: '${spot.id} [$dil] slogan boş olmamalı',
          );
          expect(
            icerik.neden.trim(),
            isNotEmpty,
            reason: '${spot.id} [$dil] neden boş olmamalı',
          );
          expect(
            icerik.delilTuru.trim(),
            isNotEmpty,
            reason: '${spot.id} [$dil] delilTuru boş olmamalı',
          );
          expect(
            icerik.delilMetni.trim(),
            isNotEmpty,
            reason: '${spot.id} [$dil] delilMetni boş olmamalı',
          );
          expect(
            icerik.delilKaynagi.trim(),
            isNotEmpty,
            reason: '${spot.id} [$dil] delilKaynagi boş olmamalı',
          );
          expect(
            icerik.adimlar.length,
            greaterThanOrEqualTo(3),
            reason: '${spot.id} [$dil] en az 3 adım içermeli',
          );
          expect(
            icerik.adimlar.every((adim) => adim.trim().isNotEmpty),
            isTrue,
            reason: '${spot.id} [$dil] boş adım içermemeli',
          );
        }
      }

      final sigara = KamuSpotuService.idIleBul('sigara');
      expect(sigara, isNotNull);
      expect(sigara!.tr.baslik.trim(), isNotEmpty);
      expect(sigara.en.baslik.trim(), isNotEmpty);
      expect(sigara.tr.baslik, isNot(equals(sigara.en.baslik)));
      expect(sigara.tr.destekHatti.trim(), isNotEmpty);
      expect(sigara.en.destekHatti.trim(), isNotEmpty);

      expect(KamuSpotuService.gununSpotu(), isNotNull);
      expect(kamuSpotuUiMetni('baslik', 'tr'), 'Kamu Spotu');
      expect(kamuSpotuUiMetni('baslik', 'en'), 'Public Awareness');
      expect(kamuSpotuKategoriEtiketi(null, 'tr'), 'Tümü');
      expect(
        kamuSpotuKategoriEtiketi(KamuSpotuKategori.bagimlilik, 'en'),
        'Addictions',
      );
    });

    test('Arama ve kategori filtrelemesi doğru çalışır', () {
      final trSonuc = KamuSpotuService.ara('sigara', dil: 'tr');
      expect(trSonuc, isNotEmpty);
      expect(trSonuc.any((s) => s.id == 'sigara'), isTrue);

      final enSonuc = KamuSpotuService.ara('smoking', dil: 'en');
      expect(enSonuc, isNotEmpty);
      expect(enSonuc.any((s) => s.id == 'sigara'), isTrue);

      final bagimlilik = KamuSpotuService.ara(
        '',
        kategori: KamuSpotuKategori.bagimlilik,
        dil: 'tr',
      );
      expect(bagimlilik, isNotEmpty);
      expect(
        bagimlilik.every((s) => s.kategori == KamuSpotuKategori.bagimlilik),
        isTrue,
      );
      expect(bagimlilik.any((s) => s.id == 'sigara'), isTrue);
      expect(bagimlilik.any((s) => s.id == 'israf'), isFalse);

      final eslesmeyen = KamuSpotuService.ara(
        'zzzz_eslesmeyen_kamu_spotu_999',
        dil: 'tr',
      );
      expect(eslesmeyen, isEmpty);
    });

    test(
      'Harekesiz Arapça arama harekeli ayet ve hadis terimlerini eşleştirir',
      () {
        final tehluke = KamuSpotuService.ara('التهلكة', dil: 'ar');
        expect(tehluke.any((s) => s.id == 'sigara'), isTrue);

        final hamr = KamuSpotuService.ara('الخمر', dil: 'ar');
        expect(hamr.any((s) => s.id == 'alkol'), isTrue);
        expect(hamr.any((s) => s.id == 'kumar'), isTrue);

        final muskir = KamuSpotuService.ara('مسكر', dil: 'ar');
        expect(muskir.any((s) => s.id == 'alkol'), isTrue);
      },
    );

    test('BirakmaTakibi tasarruf ve kilometre taşı hesaplaması doğrudur', () {
      final baslangic = DateTime(2026, 1, 1, 10, 0);
      final takip = BirakmaTakibi(
        spotId: 'sigara',
        baslangicZamani: baslangic,
        gunlukMaliyet: 80,
      );

      final ucGunSonra = baslangic.add(const Duration(days: 3, hours: 12));
      expect(takip.gecenGun(ucGunSonra), 3);
      expect(takip.gecenSaat(ucGunSonra), 84);
      expect(takip.birikenTasarruf(ucGunSonra), closeTo(280.0, 0.01));
      expect(takip.ulasilanKilometreTasi(ucGunSonra), 3);
      expect(takip.sonrakiKilometreTasi(ucGunSonra), 7);
    });

    test(
      'KamuSpotuTakipServisi yanlış türdeki SharedPreferences değerlerinde TypeError fırlatmaz',
      () async {
        SharedPreferences.setMockInitialValues({
          'kamu_spotu_kaydedilenler': 'bozuk_string',
          'kamu_spotu_tamamlanan_adimlar': <String>['0', '1'],
          'kamu_spotu_birakma_takibi': <String>['sigara'],
        });
        KamuSpotuTakipServisi.debugReset();
        await KamuSpotuTakipServisi.init();

        expect(KamuSpotuTakipServisi.kaydedilenler(), isEmpty);
        expect(KamuSpotuTakipServisi.tamamlananAdimlar('sigara'), isEmpty);
        expect(KamuSpotuTakipServisi.takipBul('sigara'), isNull);
        expect(KamuSpotuTakipServisi.aktifTakipler(), isEmpty);

        await KamuSpotuTakipServisi.adimDegistir('sigara', 0);
        await KamuSpotuTakipServisi.takipBaslat('sigara', gunlukMaliyet: 50);

        expect(KamuSpotuTakipServisi.tamamlananAdimlar('sigara'), {0});
        expect(KamuSpotuTakipServisi.takipBul('sigara'), isNotNull);
        expect(KamuSpotuTakipServisi.aktifTakipler().length, 1);
      },
    );
  });

  group('KamuSpotuPage widget testleri', () {
    testWidgets(
      '360x640 dar ekranda taşma olmadan açılır ve sigara detay/paylaşım akışı çalışır',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: const KamuSpotuPage(),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(find.byKey(const Key('kamu_spotu_arama_input')), findsOneWidget);
        expect(find.byKey(const Key('kamu_spotu_kat_tumu')), findsOneWidget);
        expect(
          find.byKey(const Key('kamu_spotu_kat_kaydedilenler')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('kamu_spotu_kat_bagimlilik')),
          findsOneWidget,
        );

        final gununDetay = find.byKey(const Key('kamu_spotu_gunun_detay'));
        await _dikeyKaydirVeBul(tester, gununDetay);
        expect(gununDetay, findsOneWidget);

        final sonrakiButon = find.byKey(const Key('kamu_spotu_sonraki_buton'));
        await _dikeyKaydirVeBul(tester, sonrakiButon);
        expect(sonrakiButon, findsOneWidget);

        await tester.tap(sonrakiButon);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final bagimlilikChip =
            find.byKey(const Key('kamu_spotu_kat_bagimlilik'));
        await tester.ensureVisible(bagimlilikChip);
        await tester.pumpAndSettle();
        await tester.tap(bagimlilikChip);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('kamu_spotu_karti_israf')), findsNothing);

        final tumuChip = find.byKey(const Key('kamu_spotu_kat_tumu'));
        await tester.ensureVisible(tumuChip);
        await tester.pumpAndSettle();
        await tester.tap(tumuChip);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('kamu_spotu_arama_input')),
          'zzzz_bulunamaz_999',
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('kamu_spotu_sonuc_yok')), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('kamu_spotu_arama_input')),
          '',
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('kamu_spotu_sonuc_yok')), findsNothing);

        final sigaraKarti = find.byKey(const Key('kamu_spotu_karti_sigara'));
        await _dikeyKaydirVeBul(tester, sigaraKarti);
        expect(sigaraKarti, findsOneWidget);

        await tester.tap(sigaraKarti);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final paylasButon =
            find.byKey(const Key('kamu_spotu_paylas_buton_sigara'));
        await _dikeyKaydirVeBul(tester, paylasButon);
        expect(paylasButon, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Yer imi kaydetme, adım checklist işaretleme ve sigara bırakma takibi çalışır',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: const KamuSpotuPage(),
          ),
        );
        await tester.pumpAndSettle();

        final sigaraKaydet = find.byKey(const Key('kamu_spotu_kaydet_sigara'));
        await _dikeyKaydirVeBul(tester, sigaraKaydet);
        await tester.tap(sigaraKaydet);
        await tester.pumpAndSettle();
        expect(KamuSpotuTakipServisi.kayitliMi('sigara'), isTrue);

        final kaydedilenlerChip =
            find.byKey(const Key('kamu_spotu_kat_kaydedilenler'));
        await tester.ensureVisible(kaydedilenlerChip);
        await tester.pumpAndSettle();
        await tester.tap(kaydedilenlerChip);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('kamu_spotu_karti_sigara')), findsOneWidget);
        expect(find.byKey(const Key('kamu_spotu_karti_israf')), findsNothing);

        await tester.tap(find.byKey(const Key('kamu_spotu_karti_sigara')));
        await tester.pumpAndSettle();

        final maliyetInput =
            find.byKey(const Key('kamu_spotu_maliyet_input_sigara'));
        expect(maliyetInput, findsOneWidget);
        await tester.enterText(maliyetInput, '85');
        await tester.pumpAndSettle();

        final takipBaslat =
            find.byKey(const Key('kamu_spotu_takip_baslat_sigara'));
        await tester.tap(takipBaslat);
        await tester.pumpAndSettle();

        final aktifTakip = KamuSpotuTakipServisi.takipBul('sigara');
        expect(aktifTakip, isNotNull);
        expect(aktifTakip!.gunlukMaliyet, 85);
        expect(find.text('1G'), findsOneWidget);
        expect(find.text('90G'), findsOneWidget);

        final ilkAdim = find.byKey(const Key('kamu_spotu_adim_sigara_0'));
        await _dikeyKaydirVeBul(tester, ilkAdim);
        await tester.tap(ilkAdim);
        await tester.pumpAndSettle();

        expect(KamuSpotuTakipServisi.tamamlananAdimlar('sigara'), {0});
        final toplamAdim = KamuSpotuService.idIleBul('sigara')!.adimlar('tr').length;
        expect(find.text('1/$toplamAdim'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '360x640 dar ekranda ve 1.3x yazı ölçeğinde sıfır taşma sağlanır',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await KamuSpotuTakipServisi.takipBaslat('sigara', gunlukMaliyet: 75);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.3),
                ),
                child: child!,
              );
            },
            home: const KamuSpotuPage(),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final sigaraKarti = find.byKey(const Key('kamu_spotu_karti_sigara'));
        await _dikeyKaydirVeBul(tester, sigaraKarti);
        await tester.tap(sigaraKarti);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Canlı dil değişiminde başlık Public Awareness olur ve İngilizce içerik görünür',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: const KamuSpotuPage(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Kamu Spotu'), findsOneWidget);

        LanguageManager.activeLanguage.value = 'en';
        await tester.pumpAndSettle();

        expect(find.text('Public Awareness'), findsOneWidget);
        expect(find.text('Kamu Spotu'), findsNothing);

        final sigara = KamuSpotuService.idIleBul('sigara');
        expect(sigara, isNotNull);
        expect(find.text(sigara!.baslik('en')), findsAtLeastNWidgets(1));
        expect(
          find.text(kamuSpotuKategoriEtiketi(KamuSpotuKategori.bagimlilik, 'en')),
          findsAtLeastNWidgets(1),
        );
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('AppDrawer Kamu Spotu entegrasyon testi', () {
    testWidgets(
      'AppDrawer içinde drawer_kamu_spotu bulunur ve tıklandığında KamuSpotuPage açılır',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: Scaffold(
              drawer: AppDrawer(
                seciliSehir: 'İstanbul',
                hicriTarih: '15 Ramazan 1447',
                onSehirSec: () {},
                onAyarlar: () {},
              ),
              body: const SizedBox.shrink(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scaffoldState =
            tester.state<ScaffoldState>(find.byType(Scaffold));
        scaffoldState.openDrawer();
        await tester.pumpAndSettle();

        final drawerItem = find.byKey(const Key('drawer_kamu_spotu'));
        await tester.scrollUntilVisible(
          drawerItem,
          200,
          scrollable: find
              .descendant(
                of: find.byType(Drawer),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.ensureVisible(drawerItem);
        await tester.pumpAndSettle();

        expect(drawerItem, findsOneWidget);

        await tester.tap(drawerItem);
        await tester.pumpAndSettle();

        expect(find.byType(KamuSpotuPage), findsOneWidget);
        expect(find.text('Kamu Spotu'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  testWidgets(
    'Detay sheet odaklanmış maliyet alanı ile kapatıldığında controller hatası oluşmaz',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const KamuSpotuPage(),
        ),
      );
      await tester.pumpAndSettle();

      final sigaraKarti = find.byKey(const Key('kamu_spotu_karti_sigara'));
      await _dikeyKaydirVeBul(tester, sigaraKarti);
      await tester.tap(sigaraKarti);
      await tester.pumpAndSettle();

      final maliyetInput =
          find.byKey(const Key('kamu_spotu_maliyet_input_sigara'));
      expect(maliyetInput, findsOneWidget);
      await tester.tap(maliyetInput);
      await tester.enterText(maliyetInput, '100');
      await tester.pump();

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();

      expect(maliyetInput, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
