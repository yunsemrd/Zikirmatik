import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/privacy_page.dart';
import 'package:zikirmatik/settings_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';

Widget _ayarlarUygulamasiOlustur({
  double yaziOlcegi = 1.0,
  VoidCallback? onDilSec,
  VoidCallback? onBildirim,
  VoidCallback? onGorunumDegisti,
}) {
  return MaterialApp(
    theme: AppTheme.dark,
    builder: (context, child) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(yaziOlcegi),
        ),
        child: child!,
      );
    },
    home: SettingsPage(
      onDilSec: onDilSec ?? () {},
      onBildirim: onBildirim ?? () {},
      onGorunumDegisti: onGorunumDegisti ?? () {},
    ),
  );
}

Finder _ayarlarScrollable() {
  return find
      .descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      )
      .first;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    await StorageService.init();
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  tearDown(() {
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  group('SettingsPage kapsamlı widget testleri', () {
    testWidgets(
      '360x640 dar ekranda ve 1.3x yazı ölçeğinde tr, en, ar, de, ru, id dillerinde sıfır taşma ile açılır ve kaydırılır',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        for (final dil in const ['tr', 'en', 'ar', 'de', 'ru', 'id']) {
          LanguageManager.init(dil);

          await tester.pumpWidget(
            _ayarlarUygulamasiOlustur(yaziOlcegi: 1.3),
          );
          await tester.pumpAndSettle();

          expect(
            tester.takeException(),
            isNull,
            reason: '$dil dilinde 360x640 (1.3x) açılışta taşma olmamalı',
          );

          final scrollable = _ayarlarScrollable();
          for (var i = 0; i < 6; i++) {
            await tester.drag(scrollable, const Offset(0, -450));
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason:
                  '$dil dilinde 360x640 (1.3x) kaydırma #$i sırasında taşma olmamalı',
            );
          }

          await tester.scrollUntilVisible(
            find.text(ceviri('gizlilik')),
            250,
            scrollable: scrollable,
          );
          await tester.pumpAndSettle();
          expect(
            find.text(ceviri('gizlilik')),
            findsOneWidget,
            reason: '$dil dilinde listenin sonuna kadar kaydırılabilmeli',
          );
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'Sade 4 kartlı yapı tüm temel ayarları gösterir, kaldırılan ayarları gizler ve bildirim satırı onBildirim çağırır',
      (tester) async {
        var bildirimCagrildi = 0;
        await tester.pumpWidget(
          _ayarlarUygulamasiOlustur(onBildirim: () => bildirimCagrildi++),
        );
        await tester.pumpAndSettle();

        expect(find.byType(TextField), findsNothing);

        expect(find.text(ceviri('gorunum')), findsOneWidget);
        expect(find.text(ceviri('tema_rengi')), findsOneWidget);
        expect(find.text('Yazı boyutu'), findsNothing);
        expect(find.text('Saat formatı'), findsNothing);
        expect(find.text(ceviri('ana_ekran_ozellestir')), findsNothing);

        expect(find.text(ceviri('zikir_geri_bildirim')), findsOneWidget);
        expect(find.text(ceviri('titresim')), findsOneWidget);
        expect(find.text(ceviri('tik_sesi')), findsNothing);
        expect(find.text(ceviri('ekran_acik')), findsNothing);
        expect(find.text(ceviri('sifirlama_onayi')), findsOneWidget);

        expect(find.text(ceviri('arka_plan_kabe')), findsNothing);
        expect(find.text(ceviri('geri_sayim_saniye')), findsNothing);

        final scrollable = _ayarlarScrollable();
        await tester.scrollUntilVisible(
          find.text(ceviri('vakitler_bildirimler')),
          250,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();

        expect(find.text(ceviri('vakitler_bildirimler')), findsOneWidget);
        expect(find.text(ceviri('bildirim_secenekleri')), findsOneWidget);
        expect(find.text('Ezan bildirim sesi'), findsNothing);
        expect(find.text(ceviri('hesaplama_yontemi')), findsNothing);
        expect(find.text(ceviri('mezhep')), findsNothing);
        expect(find.text(ceviri('hicri_kaydirma')), findsNothing);

        await tester.tap(find.text(ceviri('bildirim_secenekleri')));
        await tester.pumpAndSettle();
        expect(bildirimCagrildi, 1);

        await tester.scrollUntilVisible(
          find.text(ceviri('gizlilik')),
          250,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();

        expect(find.text(ceviri('uygulama')), findsOneWidget);
        expect(find.text(ceviri('dil')), findsOneWidget);
        expect(find.text('Yedekle'), findsNothing);
        expect(find.text(ceviri('gizlilik')), findsOneWidget);
        expect(find.text('Ayarları varsayılana döndür'), findsNothing);
        expect(find.text('Tüm verileri sıfırla'), findsNothing);
      },
    );

    testWidgets(
      'Tema rengi alt seçim penceresinden değiştirildiğinde StorageService notifier\'ı canlı güncellenir',
      (tester) async {
        final temaDegisimleri = <String>[];
        void temaDinle() =>
            temaDegisimleri.add(StorageService.temaRengiNotifier.value);

        StorageService.temaRengiNotifier.addListener(temaDinle);
        addTearDown(() {
          StorageService.temaRengiNotifier.removeListener(temaDinle);
        });

        var gorunumDegistiSayaci = 0;
        await tester.pumpWidget(
          _ayarlarUygulamasiOlustur(
            onGorunumDegisti: () => gorunumDegistiSayaci++,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text(ceviri('tema_rengi')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(ceviri('tema_zumrut')).last);
        await tester.pumpAndSettle();

        expect(StorageService.temaRengiNotifier.value, 'zumrut');
        expect(temaDegisimleri, ['zumrut']);
        expect(AppColors.gold, AppColors.temaRenkleri['zumrut']!.vurgu);
        expect(StorageService.temaRengi(), 'zumrut');
        expect(gorunumDegistiSayaci, 1);

        await tester.tap(find.text(ceviri('tema_rengi')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(ceviri('tema_safir')).last);
        await tester.pumpAndSettle();

        expect(StorageService.temaRengiNotifier.value, 'safir');
        expect(temaDegisimleri, ['zumrut', 'safir']);
        expect(AppColors.gold, AppColors.temaRenkleri['safir']!.vurgu);
        expect(gorunumDegistiSayaci, 2);

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('tema_rengi'), 'safir');

        StorageService.debugReset();
        await StorageService.init();

        expect(StorageService.temaRengi(), 'safir');
        expect(StorageService.temaRengiNotifier.value, 'safir');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Arapça (RTL) dilinde ayarlar sayfası 360x640 dar ekranda ve 1.3x ölçekte RTL yönüyle taşmasız açılır ve kaldırılan buton görünmez',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        LanguageManager.init('ar');
        await tester.pumpWidget(_ayarlarUygulamasiOlustur(yaziOlcegi: 1.3));
        await tester.pumpAndSettle();

        final baslikText = tester.widget<Text>(find.text(ceviri('gorunum')));
        expect(baslikText.textDirection, TextDirection.rtl);

        await tester.scrollUntilVisible(
          find.text(ceviri('gizlilik')),
          250,
          scrollable: _ayarlarScrollable(),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('ayarlar_varsayilana_don_buton')),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Ayarlar üzerinden PrivacyPage açılabilir ve geri dönülebilir',
      (tester) async {
        await tester.pumpWidget(_ayarlarUygulamasiOlustur());
        await tester.pumpAndSettle();

        final gizlilikSatiri = find.text(ceviri('gizlilik'));
        await tester.scrollUntilVisible(
          gizlilikSatiri,
          250,
          scrollable: _ayarlarScrollable(),
        );
        await tester.ensureVisible(gizlilikSatiri);
        await tester.pumpAndSettle();

        expect(gizlilikSatiri, findsOneWidget);
        await tester.tap(gizlilikSatiri);
        await tester.pumpAndSettle();

        expect(find.byType(PrivacyPage), findsOneWidget);
        expect(find.byType(SettingsPage), findsNothing);
        expect(
          find.text(PrivacyPage.maddelerForDil('tr').first.baslik),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(find.byType(PrivacyPage), findsNothing);
        expect(find.byType(SettingsPage), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'StorageService.init tek seferlik ayar_sadelestirme_v1 migrasyonu niş anahtarları temizler, ramazan_modu ve verileri korur',
      () async {
        SharedPreferences.setMockInitialValues({
          'Zikir Sayisi': 77,
          'secili sehir': 'İSTANBUL',
          'ramazan_modu': true,
          'vakit_hatirlatma_dk': 20,
          'yazi_tipi': 'monospace',
          'hicri_kaydirma': 1,
          'hesaplama_yuksek_enlem': 2,
          'sehir_turkiye_kapali': true,
          'vakit_hatirlatmalari': ['0:15'],
          'ana_ekran_hizli_erisim': ['kuran'],
        });
        StorageService.debugReset();
        await StorageService.init();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('ayar_sadelestirme_v1'), isTrue);

        expect(prefs.containsKey('yazi_tipi'), isFalse);
        expect(StorageService.hicriKaydirma(), 0);
        expect(StorageService.hesaplamaYontemi(), 13);
        expect(StorageService.mezhep(), 1);
        expect(StorageService.yuksekEnlem(), 0);
        expect(prefs.containsKey('sehir_turkiye_kapali'), isFalse);
        expect(StorageService.vakitHatirlatmalariSync(), isEmpty);
        expect(prefs.containsKey('ana_ekran_hizli_erisim'), isFalse);

        expect(StorageService.ramazanModu(), isTrue);
        expect(StorageService.vakitHatirlatmaDakika(), 20);
        expect(StorageService.loadAllSync()['counter'], 77);
        expect(StorageService.loadAllSync()['city'], 'İSTANBUL');
      },
    );

    test(
      'StorageService.init ayar_sadelestirme_v3 migrasyonu kaldırılan 3 ayar anahtarını ve eski bildirim imzasını temizler',
      () async {
        SharedPreferences.setMockInitialValues({
          'ayar_sadelestirme_v1': true,
          'ayar_sadelestirme_v2': true,
          'Zikir Sayisi': 42,
          'gorunum_yazi_olcegi': 3,
          'zikir_ekran_acik': true,
          'ezan_ses_modu': 2,
          'son_bildirim_imzasi': 'eski_imza',
        });
        StorageService.debugReset();
        await StorageService.init();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('ayar_sadelestirme_v3'), isTrue);
        expect(prefs.containsKey('gorunum_yazi_olcegi'), isFalse);
        expect(prefs.containsKey('zikir_ekran_acik'), isFalse);
        expect(prefs.containsKey('ezan_ses_modu'), isFalse);
        expect(prefs.containsKey('son_bildirim_imzasi'), isFalse);

        expect(StorageService.loadAllSync()['counter'], 42);
      },
    );

    test(
      'StorageService.init ayar_sadelestirme_v6 migrasyonu eski ana ekran ozellestirme anahtarlarini temizler, verileri korur',
      () async {
        SharedPreferences.setMockInitialValues({
          'ayar_sadelestirme_v1': true,
          'ayar_sadelestirme_v2': true,
          'ayar_sadelestirme_v3': true,
          'ayar_sadelestirme_v4': true,
          'ayar_sadelestirme_v5': true,
          'Zikir Sayisi': 55,
          'secili sehir': 'ANKARA',
          'tema_rengi': 'zumrut',
          'gizli_bolumler': ['vakit_karti'],
          'gorunum_kerahat_gizle': true,
          'ana_ekran_bolum_sirasi': ['zikir_halkasi', 'vakit_karti'],
        });
        StorageService.debugReset();
        await StorageService.init();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('ayar_sadelestirme_v6'), isTrue);
        expect(prefs.containsKey('gizli_bolumler'), isFalse);
        expect(prefs.containsKey('gorunum_kerahat_gizle'), isFalse);
        expect(prefs.containsKey('ana_ekran_bolum_sirasi'), isFalse);

        expect(StorageService.loadAllSync()['counter'], 55);
        expect(StorageService.loadAllSync()['city'], 'ANKARA');
        expect(StorageService.temaRengi(), 'zumrut');
      },
    );

    test(
      'StorageService.init ayar_sadelestirme_v7 migrasyonu hesaplama yontemi, mezhep ve hicri kaydirma anahtarlarini temizler',
      () async {
        SharedPreferences.setMockInitialValues({
          'ayar_sadelestirme_v1': true,
          'ayar_sadelestirme_v2': true,
          'ayar_sadelestirme_v3': true,
          'ayar_sadelestirme_v4': true,
          'ayar_sadelestirme_v5': true,
          'ayar_sadelestirme_v6': true,
          'Zikir Sayisi': 88,
          'secili sehir': 'İZMİR',
          'tema_rengi': 'safir',
          'hesaplama_yontemi': 3,
          'hesaplama_mezhep': 0,
          'hicri_kaydirma': 1,
          'son_bildirim_imzasi': 'eski_imza',
        });
        StorageService.debugReset();
        await StorageService.init();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('ayar_sadelestirme_v7'), isTrue);
        expect(prefs.containsKey('hesaplama_yontemi'), isFalse);
        expect(prefs.containsKey('hesaplama_mezhep'), isFalse);
        expect(prefs.containsKey('hicri_kaydirma'), isFalse);
        expect(prefs.containsKey('son_bildirim_imzasi'), isFalse);

        expect(StorageService.hesaplamaYontemi(), 13);
        expect(StorageService.mezhep(), 1);
        expect(StorageService.hicriKaydirma(), 0);
        expect(StorageService.loadAllSync()['counter'], 88);
        expect(StorageService.loadAllSync()['city'], 'İZMİR');
        expect(StorageService.temaRengi(), 'safir');
      },
    );
  });
}
