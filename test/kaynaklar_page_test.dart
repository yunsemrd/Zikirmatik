import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/kaynaklar_icerik.dart';
import 'package:zikirmatik/kaynaklar_page.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/app_drawer.dart';

Future<void> _sayfayaKaydirVeBul(
  WidgetTester tester,
  Finder hedef,
) async {
  if (hedef.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      hedef,
      250,
      scrollable: find.byType(Scrollable).first,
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
    await StorageService.init();
    LanguageManager.init('tr');
  });

  tearDown(() {
    LanguageManager.init('tr');
  });

  group('KaynaklarMetin 18 dil bütünlüğü', () {
    test('Tüm dillerde tüm alanlar dolu ve Latin olmayan diller çevrilmiş', () {
      expect(kaynaklarMetinHaritasi.length, dunyaDilleriMap.length);

      for (final dil in dunyaDilleriMap.keys) {
        final metin = kaynaklarMetinHaritasi[dil];
        expect(metin, isNotNull, reason: '$dil eksik');
        for (final deger in [
          metin!.giris,
          metin.bolumKuran,
          metin.bolumVakitler,
          metin.bolumYaziTipleri,
          metin.bolumLisanslar,
          metin.kuranArapcaBaslik,
          metin.kuranArapcaAciklama,
          metin.kuranApiBaslik,
          metin.kuranApiAciklama,
          metin.kuranTrBaslik,
          metin.kuranTrAciklama,
          metin.kuranEnBaslik,
          metin.kuranEnAciklama,
          metin.vakitPaketBaslik,
          metin.vakitPaketAciklama,
          metin.vakitImsakiyemBaslik,
          metin.vakitImsakiyemAciklama,
          metin.vakitDiyanetBaslik,
          metin.vakitDiyanetAciklama,
          metin.vakitAladhanBaslik,
          metin.vakitAladhanAciklama,
          metin.acikKaynakAltBaslik,
          metin.telifNotu,
        ]) {
          expect(deger.trim(), isNotEmpty, reason: '$dil içinde boş alan var');
        }
      }

      final tr = kaynaklarMetinHaritasi['tr']!;
      for (final deger in [
        tr.giris,
        tr.bolumKuran,
        tr.bolumVakitler,
        tr.bolumYaziTipleri,
        tr.bolumLisanslar,
        tr.kuranArapcaBaslik,
        tr.kuranArapcaAciklama,
        tr.kuranApiBaslik,
        tr.kuranApiAciklama,
        tr.kuranTrBaslik,
        tr.kuranTrAciklama,
        tr.kuranEnBaslik,
        tr.kuranEnAciklama,
        tr.vakitPaketBaslik,
        tr.vakitPaketAciklama,
        tr.vakitImsakiyemBaslik,
        tr.vakitImsakiyemAciklama,
        tr.vakitDiyanetBaslik,
        tr.vakitDiyanetAciklama,
        tr.vakitAladhanBaslik,
        tr.vakitAladhanAciklama,
        tr.acikKaynakAltBaslik,
        tr.telifNotu,
      ]) {
        expect(deger, isNot(contains('—')), reason: 'TR metninde uzun tire olmamalı');
      }

      final en = kaynaklarMetinHaritasi['en']!;
      for (final dil in const ['ar', 'ru', 'kk', 'fa', 'ur']) {
        final m = kaynaklarMetinHaritasi[dil]!;
        expect(m.giris, isNot(en.giris), reason: '$dil giris çevrilmemiş');
        expect(
          m.bolumKuran,
          isNot(en.bolumKuran),
          reason: '$dil bolumKuran çevrilmemiş',
        );
        expect(
          m.bolumVakitler,
          isNot(en.bolumVakitler),
          reason: '$dil bolumVakitler çevrilmemiş',
        );
        expect(
          m.bolumYaziTipleri,
          isNot(en.bolumYaziTipleri),
          reason: '$dil bolumYaziTipleri çevrilmemiş',
        );
        expect(
          m.bolumLisanslar,
          isNot(en.bolumLisanslar),
          reason: '$dil bolumLisanslar çevrilmemiş',
        );
        expect(
          m.telifNotu,
          isNot(en.telifNotu),
          reason: '$dil telifNotu çevrilmemiş',
        );
      }
    });
  });

  group('KaynaklarPage içerik ve etkileşim', () {
    testWidgets(
      'TR ve EN dillerinde tüm kaynaklar, telif notu ve sürüm bilgisi gösterilir',
      (tester) async {
        for (final dil in const ['tr', 'en']) {
          LanguageManager.init(dil);
          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey('kaynaklar_$dil'),
              theme: AppTheme.dark,
              home: const KaynaklarPage(uygulamaSurum: '1.3.41'),
            ),
          );
          await tester.pumpAndSettle();

          for (final beklenen in [
            tanzilTelifBildirimi,
            'tanzil.net',
            'api.alquran.cloud/v1/quran/',
            'tr.wikisource.org',
            'github.com/yunsemrd/Zikirmatik',
            'ezanvakti.imsakiyem.com',
            'namazvakti.mtopal.dev',
            'api.aladhan.com',
            'Lora',
            'Inter',
            'Amiri',
            'scripts.sil.org/OFL',
            ceviri('acik_kaynak_lisanslari'),
            'Kaaba Photo: Ishan (@seefromthesky)',
            'github.com/yunsemrd • MIT',
            'Zikirmatik v1.3.41',
          ]) {
            final finder = find.text(beklenen);
            await _sayfayaKaydirVeBul(tester, finder);
            expect(
              finder,
              findsOneWidget,
              reason: '$dil dilinde "$beklenen" görünmeli',
            );
          }

          for (final parca in const [
            'CC BY 3.0',
            'Elmalılı',
            'Marmaduke Pickthall',
          ]) {
            final finder = find.textContaining(parca);
            await tester.scrollUntilVisible(
              finder,
              -250,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.ensureVisible(finder);
            await tester.pumpAndSettle();
            expect(finder, findsOneWidget);
          }
        }
      },
    );

    testWidgets(
      'Tüm bağlantılar doğru Uri ile açılır ve Açık Kaynak Lisansları LicensePage açar',
      (tester) async {
        final acilanUriler = <Uri>[];

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: KaynaklarPage(
              uygulamaSurum: '1.3.41',
              urlAcici: (uri) async {
                acilanUriler.add(uri);
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final beklenenBaglantilar = <String, String>{
          'kaynaklar_tanzil_kart': 'https://tanzil.net',
          'kaynaklar_alquran_kart': 'https://alquran.cloud',
          'kaynaklar_turkce_meal_kart': 'https://tr.wikisource.org',
          'kaynaklar_vakit_paketi_kart':
              'https://github.com/yunsemrd/Zikirmatik/releases/tag/vakit-data',
          'kaynaklar_imsakiyem_kart': 'https://ezanvakti.imsakiyem.com',
          'kaynaklar_diyanet_kart': 'https://namazvakti.mtopal.dev',
          'kaynaklar_aladhan_kart': 'https://aladhan.com',
          'kaynaklar_font_lora': 'https://github.com/cyrealtype/Lora-Cyrillic',
          'kaynaklar_font_inter': 'https://github.com/rsms/inter',
          'kaynaklar_font_amiri': 'https://github.com/aliftype/amiri',
          'kaynaklar_font_ofl': 'https://scripts.sil.org/OFL',
          'kaynaklar_github_buton': 'https://github.com/yunsemrd',
        };

        for (final giris in beklenenBaglantilar.entries) {
          final kart = find.byKey(Key(giris.key));
          await _sayfayaKaydirVeBul(tester, kart);
          await tester.tap(kart);
          await tester.pumpAndSettle();
        }

        expect(
          acilanUriler.map((u) => u.toString()).toList(),
          beklenenBaglantilar.values.toList(),
        );

        final lisansButon = find.byKey(
          const Key('kaynaklar_acik_kaynak_lisanslari_buton'),
        );
        await _sayfayaKaydirVeBul(tester, lisansButon);
        await tester.tap(lisansButon);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(LicensePage), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AppDrawer içinden KaynaklarPage v${AppDrawer.mevcutSurum} ile açılır ve geri butonuyla kapanır',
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

        tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('drawer_kaynaklar_buton')));
        await tester.pumpAndSettle();

        final sayfa = tester.widget<KaynaklarPage>(find.byType(KaynaklarPage));
        expect(sayfa.uygulamaSurum, AppDrawer.mevcutSurum);

        await tester.tap(find.byKey(const Key('kaynaklar_geri_buton')));
        await tester.pumpAndSettle();

        expect(find.byType(KaynaklarPage), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'RTL dillerinde (ar, fa, ur) yerel metinler RTL, telif ve URL metinleri LTR olur',
      (tester) async {
        for (final dil in const ['ar', 'fa', 'ur']) {
          LanguageManager.init(dil);
          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey('rtl_$dil'),
              theme: AppTheme.dark,
              home: const KaynaklarPage(uygulamaSurum: '1.3.41'),
            ),
          );
          await tester.pumpAndSettle();

          final rtlTexts = tester
              .widgetList<Text>(find.byType(Text))
              .where((t) => t.textDirection == TextDirection.rtl)
              .toList();
          expect(
            rtlTexts.length,
            greaterThanOrEqualTo(4),
            reason: '$dil dilinde RTL metinler bulunmalı',
          );

          final telifText = tester.widget<Text>(find.text(tanzilTelifBildirimi));
          expect(telifText.textDirection, TextDirection.ltr);

          final urlText = tester.widget<Text>(find.text('tanzil.net'));
          expect(urlText.textDirection, TextDirection.ltr);
        }
      },
    );

    testWidgets(
      '360x640 dar ekranda ve 1.3x yazı ölçeğinde tr, en, ar, de, ru, id dillerinde sıfır taşma ile kaydırılır',
      (tester) async {
        final hatalar = <FlutterErrorDetails>[];
        final eskiIsleyici = FlutterError.onError;
        FlutterError.onError = hatalar.add;

        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;

        try {
          for (final dil in const ['tr', 'en', 'ar', 'de', 'ru', 'id']) {
            LanguageManager.init(dil);
            await tester.pumpWidget(
              MaterialApp(
                key: ValueKey('dar_$dil'),
                theme: AppTheme.dark,
                builder: (context, child) {
                  return MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: const TextScaler.linear(1.3),
                    ),
                    child: child!,
                  );
                },
                home: const KaynaklarPage(uygulamaSurum: '1.3.41'),
              ),
            );
            await tester.pumpAndSettle();

            final scrollable = find.byType(Scrollable).first;
            for (var i = 0; i < 6; i++) {
              await tester.drag(scrollable, const Offset(0, -350));
              await tester.pumpAndSettle();
            }

            expect(
              hatalar,
              isEmpty,
              reason: '$dil dilinde KaynaklarPage taşma olmamalı',
            );
            expect(tester.takeException(), isNull);
          }
        } finally {
          FlutterError.onError = eskiIsleyici;
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        }
      },
    );
  });
}
