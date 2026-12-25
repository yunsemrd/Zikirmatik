import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/settings_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    StorageService.debugReset();
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  group('Tema renkleri', () {
    test('Tum tema renkleri tanimli ve benzersiz olmali', () {
      expect(
        AppColors.temaRenkleri.keys,
        containsAll(<String>['altin', 'zumrut', 'safir', 'bakir']),
      );
      expect(AppColors.temaRenkleri.length, 4);
    });

    test('temaRengiUygula her tema icin dogru gold ve goldBright ayarlar', () {
      for (final girdi in AppColors.temaRenkleri.entries) {
        AppColors.temaRengiUygula(girdi.key);

        expect(AppColors.gold, girdi.value.vurgu, reason: girdi.key);
        expect(AppColors.goldBright, girdi.value.parlak, reason: girdi.key);
      }
    });

    test('AppTheme.olustur her tema rengi icin dogru primary renk uretir', () {
      for (final girdi in AppColors.temaRenkleri.entries) {
        final tema = AppTheme.olustur(temaRengi: girdi.key);

        expect(AppColors.gold, girdi.value.vurgu, reason: girdi.key);
        expect(AppColors.goldBright, girdi.value.parlak, reason: girdi.key);
        expect(tema.colorScheme.primary, girdi.value.vurgu, reason: girdi.key);
        expect(
          tema.colorScheme.onPrimaryContainer,
          girdi.value.parlak,
          reason: girdi.key,
        );
        expect(
          tema.progressIndicatorTheme.color,
          girdi.value.vurgu,
          reason: girdi.key,
        );
      }
    });

    test('Gecersiz tema anahtari altin varsayilanina doner', () {
      final altin = AppColors.temaRenkleri['altin']!;

      AppColors.temaRengiUygula('zumrut');
      AppColors.temaRengiUygula('gecersiz_renk');
      expect(AppColors.gold, altin.vurgu);
      expect(AppColors.goldBright, altin.parlak);

      final tema = AppTheme.olustur(temaRengi: '');
      expect(AppColors.gold, altin.vurgu);
      expect(AppColors.goldBright, altin.parlak);
      expect(tema.colorScheme.primary, altin.vurgu);
    });
  });

  group('Yazi tipleri', () {
    test('AppTheme.dark baslik ve govde icin dogru varsayilan fontlari kullanir',
        () {
      final varsayilan = AppTheme.dark;
      expect(
          varsayilan.textTheme.displayLarge?.fontFamily, AppTheme.baslikFontu);
      expect(varsayilan.textTheme.titleLarge?.fontFamily, AppTheme.baslikFontu);
      expect(varsayilan.textTheme.bodyLarge?.fontFamily, AppTheme.govdeFontu);
      expect(varsayilan.textTheme.labelMedium?.fontFamily, AppTheme.govdeFontu);
    });

    test('Arapca harfler icin Amiri yedek fontu her stilde tanimli', () {
      for (final stil in <TextStyle?>[
        AppTheme.dark.textTheme.displayLarge,
        AppTheme.dark.textTheme.titleLarge,
        AppTheme.dark.textTheme.bodyLarge,
        AppTheme.dark.textTheme.bodySmall,
        AppTheme.dark.textTheme.labelSmall,
      ]) {
        expect(
          stil?.fontFamilyFallback,
          contains(AppTheme.arapcaFontu),
          reason: 'Arapca metin Amiri ile cizilmeli',
        );
      }
    });
  });

  group('StorageService bolum siralamasi ve sifirlama', () {
    test('Diskteki bozuk, tekrarli ve eksik bolum sirasi okurken temizlenir',
        () async {
      SharedPreferences.setMockInitialValues({
        'ayar_sadelestirme_v1': true,
        'ayar_sadelestirme_v2': true,
        'ayar_sadelestirme_v3': true,
        'ayar_sadelestirme_v4': true,
        'ayar_sadelestirme_v5': true,
        'ayar_sadelestirme_v6': true,
        'ana_ekran_bolum_sirasi': [
          'kerahat_ozeti',
          'gecersiz_anahtar',
          'kerahat_ozeti',
          'zikir_halkasi',
        ],
      });
      StorageService.debugReset();
      await StorageService.init();

      final sira = StorageService.bolumSirasi();
      expect(sira.length, StorageService.varsayilanBolumSirasi.length);
      expect(sira.toSet().length, StorageService.varsayilanBolumSirasi.length);
      expect(sira.take(2).toList(), ['kerahat_ozeti', 'zikir_halkasi']);
      expect(
        sira.skip(2).toList(),
        [
          'vakit_karti',
          'vakit_seridi',
        ],
      );
    });

    test('Bolum sirasi ve gizli bolumler kaydedilip varsayilana sifirlanir',
        () async {
      SharedPreferences.setMockInitialValues({});
      StorageService.debugReset();
      await StorageService.init();

      final ozelSira = StorageService.varsayilanBolumSirasi.reversed.toList();
      await StorageService.saveBolumSirasi(ozelSira);
      await StorageService.saveGizliBolumler(['kerahat_ozeti', 'vakit_seridi']);

      expect(StorageService.bolumSirasi(), ozelSira);
      expect(
        StorageService.gizliBolumler(),
        {'kerahat_ozeti', 'vakit_seridi'},
      );

      await StorageService.saveGizliBolumler(const []);
      await StorageService.saveBolumSirasi(
          StorageService.varsayilanBolumSirasi);

      expect(StorageService.gizliBolumler(), isEmpty);
      expect(
        StorageService.bolumSirasi(),
        StorageService.varsayilanBolumSirasi,
      );
      expect(StorageService.kerahatGizle(), isFalse);
    });
  });

  group('SettingsPage tema rengi guncellemesi', () {
    testWidgets(
      'Tema rengi degistiginde anahtarlar yeni vurgu rengini hemen alir',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        StorageService.debugReset();
        await StorageService.init();
        LanguageManager.init('tr');
        AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
        addTearDown(() {
          LanguageManager.init('tr');
          StorageService.debugReset();
          AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: SettingsPage(
              onDilSec: () {},
              onBildirim: () {},
              onGorunumDegisti: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        final altinVurgu = AppColors.temaRenkleri['altin']!.vurgu;
        final zumrutVurgu = AppColors.temaRenkleri['zumrut']!.vurgu;

        final ilkAnahtarlar =
            tester.widgetList<Switch>(find.byType(Switch)).toList();
        expect(ilkAnahtarlar, isNotEmpty);
        for (final anahtar in ilkAnahtarlar) {
          expect(anahtar.activeThumbColor, altinVurgu);
        }

        await tester.tap(find.text(ceviri('tema_rengi')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(ceviri('tema_zumrut')).last);
        await tester.pumpAndSettle();

        final guncelAnahtarlar =
            tester.widgetList<Switch>(find.byType(Switch)).toList();
        expect(guncelAnahtarlar, isNotEmpty);
        for (final anahtar in guncelAnahtarlar) {
          expect(anahtar.activeThumbColor, zumrutVurgu);
          expect(anahtar.activeThumbColor, isNot(altinVurgu));
        }
      },
    );
  });
}
