import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/home_screen.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/settings_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/common/app_background.dart';
import 'package:zikirmatik/widgets/home/dhikr_ring.dart';
import 'package:zikirmatik/widgets/home/next_prayer_hero.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    await StorageService.init();
    LanguageManager.init('tr');
  });

  group('Aktif ayarlar StorageService', () {
    test('Varsayılan değerler doğrudur ve kaydedilir', () async {
      expect(StorageService.sifirlamaOnayi(), isTrue);
      expect(StorageService.ramazanModu(), isFalse);
      expect(StorageService.vakitHatirlatmaDakika(), 10);
      expect(StorageService.mezhep(), 1);

      await StorageService.saveSifirlamaOnayi(false);
      await StorageService.saveRamazanModu(true);
      await StorageService.saveVakitHatirlatmaDakika(20);
      await StorageService.saveMezhep(0);

      expect(StorageService.sifirlamaOnayi(), isFalse);
      expect(StorageService.ramazanModu(), isTrue);
      expect(StorageService.vakitHatirlatmaDakika(), 20);
      expect(StorageService.mezhep(), 0);
    });
  });

  group('NextPrayerHero saniye ayarı', () {
    test('kalanMetni saniyeGoster false iken ss:dd döner', () {
      expect(
        kalanMetni(
          const Duration(hours: 2, minutes: 5, seconds: 42),
          saniyeGoster: false,
        ),
        '02:05',
      );
      expect(
        kalanMetni(
          const Duration(minutes: 45, seconds: 19),
          saniyeGoster: false,
        ),
        '00:45',
      );
    });
  });

  group('SettingsPage UI', () {
    Widget buildSettings({
      VoidCallback? onVakitAyarlariDegisti,
      VoidCallback? onGorunumDegisti,
      VoidCallback? onBildirim,
      ValueChanged<int>? onVakitHatirlatmaDegisti,
    }) {
      return MaterialApp(
        theme: AppTheme.dark,
        home: SettingsPage(
          onDilSec: () {},
          onBildirim: onBildirim ?? () {},
          onVakitAyarlariDegisti: onVakitAyarlariDegisti ?? () {},
          onGorunumDegisti: onGorunumDegisti ?? () {},
          onVakitHatirlatmaDegisti: onVakitHatirlatmaDegisti,
        ),
      );
    }

    testWidgets('4 sade kart görünür, kaldırılan bölümler ve arama yoktur',
        (tester) async {
      var bildirimTiklandi = 0;
      await tester.pumpWidget(
        buildSettings(onBildirim: () => bildirimTiklandi++),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsNothing);
      expect(find.text(ceviri('gorunum')), findsOneWidget);
      expect(find.text('Yazı boyutu'), findsNothing);
      expect(find.text(ceviri('zikir_geri_bildirim')), findsOneWidget);
      expect(find.text('Saat formatı'), findsNothing);
      expect(find.text(ceviri('tik_sesi')), findsNothing);
      expect(find.text(ceviri('ekran_acik')), findsNothing);

      final listScrollable = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      final bildirimSatiri = find.text(ceviri('bildirim_secenekleri'));
      await tester.scrollUntilVisible(
        bildirimSatiri,
        300,
        scrollable: listScrollable,
      );
      await tester.ensureVisible(bildirimSatiri);
      await tester.pumpAndSettle();
      expect(find.text(ceviri('vakitler_bildirimler')), findsOneWidget);
      expect(bildirimSatiri, findsOneWidget);
      expect(find.text(ceviri('ana_ekran_ozellestir')), findsNothing);
      expect(find.text(ceviri('vakit_hatirlatma')), findsOneWidget);
      expect(find.text('Ezan bildirim sesi'), findsNothing);
      expect(find.text(ceviri('ramazan_modu')), findsNothing);
      expect(find.text(ceviri('kuran_devam')), findsNothing);

      final hicriSatiri = find.text(ceviri('hicri_kaydirma'));
      await tester.scrollUntilVisible(
        hicriSatiri,
        300,
        scrollable: listScrollable,
      );
      expect(hicriSatiri, findsOneWidget);

      await tester.tap(bildirimSatiri);
      await tester.pumpAndSettle();
      expect(bildirimTiklandi, 1);

      await tester.scrollUntilVisible(
        find.text(ceviri('uygulama')),
        300,
        scrollable: listScrollable,
      );
      expect(find.text(ceviri('uygulama')), findsOneWidget);
      expect(find.text('Yedekle'), findsNothing);
      expect(find.text('Ayarları varsayılana döndür'), findsNothing);
      expect(find.text('Tüm verileri sıfırla'), findsNothing);
    });

    testWidgets(
      'Vakit öncesi hatırlatma satırı bildirim satırının altında görünür ve seçim kaydedilir',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await StorageService.vakitHatirlatmalariniTemizle();
        await StorageService.saveVakitHatirlatmaDakika(20);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('vakit_hatirlatmalari', ['0:15']);

        var hatirlatmaDegisti = -1;
        await tester.pumpWidget(
          buildSettings(
            onVakitHatirlatmaDegisti: (deger) => hatirlatmaDegisti = deger,
          ),
        );
        await tester.pumpAndSettle();

        final listScrollable = find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text(ceviri('vakit_hatirlatma')),
          250,
          scrollable: listScrollable,
        );
        await tester.pumpAndSettle();

        final bildirimTop =
            tester.getTopLeft(find.text(ceviri('bildirim_secenekleri'))).dy;
        final hatirlatmaTop =
            tester.getTopLeft(find.text(ceviri('vakit_hatirlatma'))).dy;
        expect(hatirlatmaTop, greaterThan(bildirimTop));
        expect(find.text('20 ${ceviri('dk_once')}'), findsOneWidget);

        await tester.tap(find.text(ceviri('vakit_hatirlatma')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('5 ${ceviri('dk_once')}').last);
        await tester.pumpAndSettle();

        expect(StorageService.vakitHatirlatmaDakika(), 5);
        expect(StorageService.vakitHatirlatmalariSync(), isEmpty);
        expect(hatirlatmaDegisti, 5);
        expect(find.text('5 ${ceviri('dk_once')}'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Türkçe arayüzde hesaplama yöntemi ve mezhep satırları gizlenir',
      (tester) async {
        await tester.pumpWidget(buildSettings());
        await tester.pumpAndSettle();

        final listScrollable = find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text(ceviri('hicri_kaydirma')),
          250,
          scrollable: listScrollable,
        );
        await tester.pumpAndSettle();

        expect(find.text('Hesaplama yöntemi'), findsNothing);
        expect(find.text('Mezhep'), findsNothing);
        expect(StorageService.hesaplamaYontemi(), 13);
        expect(StorageService.mezhep(), 1);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Türkçe dışındaki dillerde hesaplama yöntemi ve mezhep satırları görünür ve çalışır',
      (tester) async {
        LanguageManager.init('en');
        var vakitAyarlariDegisti = 0;
        await tester.pumpWidget(
          buildSettings(onVakitAyarlariDegisti: () => vakitAyarlariDegisti++),
        );
        await tester.pumpAndSettle();

        final listScrollable = find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text('Calculation method'),
          250,
          scrollable: listScrollable,
        );
        await tester.pumpAndSettle();

        expect(find.text('Calculation method'), findsOneWidget);
        expect(find.text('School of thought'), findsOneWidget);

        await tester.tap(find.text('Calculation method'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(ceviri('yontem_mwl')).last);
        await tester.pumpAndSettle();

        expect(StorageService.hesaplamaYontemi(), 3);
        expect(vakitAyarlariDegisti, 1);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '360x640 dar ekranda ve 1.3x ölçekte SettingsPage ile _SecimSatiri alt sheeti taşma yapmaz',
      (tester) async {
        LanguageManager.init('en');
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(1.3),
            ),
            child: buildSettings(),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final listScrollable = find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text(ceviri('hesaplama_yontemi')),
          250,
          scrollable: listScrollable,
        );
        await tester.ensureVisible(find.text(ceviri('hesaplama_yontemi')));
        await tester.pumpAndSettle();

        await tester.tap(find.text(ceviri('hesaplama_yontemi')));
        await tester.pumpAndSettle();
        expect(find.text(ceviri('yontem_mwl')), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text(ceviri('yontem_mwl')).last);
        await tester.pumpAndSettle();
        expect(StorageService.hesaplamaYontemi(), 3);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Türkçe arayüzde Diyanet/Hanefi dışı kayıtlı yöntem ve mezhep görünür ve varsayılana döndürülebilir',
      (tester) async {
        LanguageManager.init('tr');
        await StorageService.saveHesaplamaYontemi(3);
        await StorageService.saveMezhep(0);
        var vakitAyarlariDegisti = 0;

        await tester.pumpWidget(
          buildSettings(onVakitAyarlariDegisti: () => vakitAyarlariDegisti++),
        );
        await tester.pumpAndSettle();

        final listScrollable = find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text(ceviri('hesaplama_yontemi')),
          250,
          scrollable: listScrollable,
        );
        await tester.pumpAndSettle();

        expect(find.text(ceviri('hesaplama_yontemi')), findsOneWidget);
        expect(find.text(ceviri('mezhep')), findsOneWidget);

        await tester.tap(find.text(ceviri('hesaplama_yontemi')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(ceviri('yontem_diyanet')).last);
        await tester.pumpAndSettle();

        expect(StorageService.hesaplamaYontemi(), 13);
        expect(vakitAyarlariDegisti, 1);

        await tester.tap(find.text(ceviri('mezhep')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(ceviri('hanefi')).last);
        await tester.pumpAndSettle();

        expect(StorageService.mezhep(), 1);
        expect(vakitAyarlariDegisti, 2);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('HomeScreen yeni ayar entegrasyonları', () {
    testWidgets(
        'Sıfırlama onayı açıkken diyalog gösterir, kapalıyken doğrudan sıfırlar',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await StorageService.saveSifirlamaOnayi(true);
      await StorageService.saveCity('İSTANBUL');

      await tester.pumpWidget(
        const MaterialApp(home: MyHomePage(title: 'Zikirmatik')),
      );
      await tester.pump();
      await tester.pump();

      final ring = find.byType(DhikrRing);
      await tester.ensureVisible(ring);
      await tester.pump();
      await tester.tap(ring);
      await tester.pump();
      expect(find.text('1'), findsOneWidget);

      final resetBtn = find.byIcon(Icons.refresh_rounded);
      await tester.ensureVisible(resetBtn);
      await tester.pump();
      await tester.tap(resetBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(ceviri('sifirla_onay_mesaji')), findsOneWidget);
      await tester.tap(find.text(ceviri('kapat')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('1'), findsOneWidget);

      await tester.tap(resetBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(ceviri('sifirla_onayla')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('0'), findsOneWidget);

      await StorageService.saveSifirlamaOnayi(false);
      await tester.tap(ring);
      await tester.pump();
      expect(find.text('1'), findsOneWidget);

      await tester.tap(resetBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(ceviri('sifirla_onay_mesaji')), findsNothing);
      expect(find.text('0'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets(
        'Kayıtlı hedef olsa da sayaç otomatik sıfırlanmaz ve Kâbe arka planı gösterilir',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('zikir_hedef', 3);
      await StorageService.saveCity('İSTANBUL');

      await tester.pumpWidget(
        const MaterialApp(home: MyHomePage(title: 'Zikirmatik')),
      );
      await tester.pump();
      await tester.pump();

      final bg = tester.widget<AppBackground>(find.byType(AppBackground));
      expect(bg.showKaaba, isTrue);

      final ring = find.byType(DhikrRing);
      await tester.ensureVisible(ring);
      await tester.pump();
      await tester.tap(ring);
      await tester.pump();
      expect(find.text('1'), findsOneWidget);

      await tester.tap(ring);
      await tester.pump();
      expect(find.text('2'), findsOneWidget);

      await tester.tap(ring);
      await tester.pump();
      expect(find.text('3'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 500));
      expect(StorageService.toplamZikir(), 3);

      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
