import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdfx/pdfx.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/quran_page.dart';
import 'package:zikirmatik/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    await StorageService.init();
    LanguageManager.init('tr');
  });

  tearDown(() {
    QuranPage.debugPdfDestekKontrolu = hasPdfSupport;
    LanguageManager.init('tr');
  });

  group('QuranPage.dilIcin çok dilli PDF yönlendirmesi', () {
    test('Türkçe, Arapça, İngilizce ve diğer diller doğru PDF sürümünü seçer', () {
      LanguageManager.init('tr');
      final tr = QuranPage.dilIcin('tr');
      expect(tr.surum, QuranSurum.turkce);
      expect(tr.pdfAsset, 'assets/turkcequran.pdf');
      expect(tr.baslik, ceviri('kuran_baslik'));

      LanguageManager.init('ar');
      final ar = QuranPage.dilIcin('ar');
      expect(ar.surum, QuranSurum.arapca);
      expect(ar.pdfAsset, 'assets/Kuran_Arapca.pdf');
      expect(ar.baslik, ceviri('kuran'));

      for (final dil in const ['en', 'de', 'fr', 'id', 'ru', 'ur', 'fa']) {
        LanguageManager.init(dil);
        final diger = QuranPage.dilIcin(dil);
        expect(diger.surum, QuranSurum.ingilizce, reason: dil);
        expect(
          diger.pdfAsset,
          'assets/Kuran_Ingilizce_Duzeltilmis_Final.pdf',
          reason: dil,
        );
        expect(diger.baslik, ceviri('ingilizce_kuran_baslik'), reason: dil);
      }
    });
  });

  group('Sure ve cüz sayfa tabloları tutarlılığı', () {
    test('Tüm sürümlerde 114 sure ve 30 cüz geçerli aralıklarda ve sıralıdır', () {
      final maksSayfalar = {
        QuranSurum.turkce: 664,
        QuranSurum.ingilizce: 737,
        QuranSurum.arapca: 264,
      };

      for (final giris in maksSayfalar.entries) {
        final surum = giris.key;
        final maks = giris.value;
        final sureler = QuranPage.sureKayitlariForSurum(surum);
        final cuzler = QuranPage.cuzSayfalariForSurum(surum);

        expect(sureler.length, 114, reason: '$surum sure sayısı');
        expect(cuzler.length, 30, reason: '$surum cüz sayısı');

        var oncekiSure = 0;
        for (final s in sureler) {
          expect(s.value, inInclusiveRange(1, maks), reason: '$surum ${s.key}');
          expect(s.value, greaterThanOrEqualTo(oncekiSure), reason: '$surum ${s.key}');
          oncekiSure = s.value;
        }

        var oncekiCuz = 0;
        for (var c = 1; c <= 30; c++) {
          final sayfa = cuzler[c]!;
          expect(sayfa, inInclusiveRange(1, maks), reason: '$surum cüz $c');
          expect(sayfa, greaterThan(oncekiCuz), reason: '$surum cüz $c');
          oncekiCuz = sayfa;
        }
      }
    });

    test('cuzBulForSayfa ve aktifSureIndexForSayfa her sürüm için doğru çalışır', () {
      expect(QuranPage.cuzBulForSayfa(1, surum: QuranSurum.ingilizce), 1);
      expect(QuranPage.cuzBulForSayfa(23, surum: QuranSurum.ingilizce), 2);
      expect(QuranPage.cuzBulForSayfa(737, surum: QuranSurum.ingilizce), 30);
      expect(QuranPage.aktifSureIndexForSayfa(52, surum: QuranSurum.ingilizce), 2);
      expect(QuranPage.aktifSureIndexForSayfa(737, surum: QuranSurum.ingilizce), 113);

      expect(QuranPage.cuzBulForSayfa(1, surum: QuranSurum.arapca), 1);
      expect(QuranPage.cuzBulForSayfa(9, surum: QuranSurum.arapca), 2);
      expect(QuranPage.cuzBulForSayfa(264, surum: QuranSurum.arapca), 30);
      expect(QuranPage.aktifSureIndexForSayfa(20, surum: QuranSurum.arapca), 2);
      expect(QuranPage.aktifSureIndexForSayfa(264, surum: QuranSurum.arapca), 112);
      expect(
        QuranPage.aktifSureIndexForSayfa(
          264,
          seciliSureIndex: 113,
          surum: QuranSurum.arapca,
        ),
        113,
      );
    });
  });

  group('Sürüme özel sayfa ve yer imi izolasyonu', () {
    test('Türkçe, İngilizce ve Arapça kayıtları izoledir', () async {
      await StorageService.saveKuranSayfa(48);
      await StorageService.saveIngilizceKuranSayfa(312);
      await StorageService.saveArapcaKuranSayfa(125);

      await StorageService.kuranYerImiDegistir(7);
      await StorageService.ingilizceKuranYerImiDegistir(99);
      await StorageService.arapcaKuranYerImiDegistir(210);

      expect(await StorageService.loadKuranSayfa(), 48);
      expect(await StorageService.loadIngilizceKuranSayfa(), 312);
      expect(await StorageService.loadArapcaKuranSayfa(), 125);
      expect(StorageService.kuranYerImleriSync(), [7]);
      expect(StorageService.ingilizceKuranYerImleriSync(), [99]);
      expect(StorageService.arapcaKuranYerImleriSync(), [210]);
    });
  });

  group('Harekesiz ve aksansız sure arama normalizasyonu', () {
    test('Arapça hareke, hemze/elif varyantları ve Türkçe aksanları eşler', () {
      expect(
        QuranPage.sureAramaNormalize('الفَاتِحَة'),
        QuranPage.sureAramaNormalize('الفاتحة'),
      );
      expect(
        QuranPage.sureAramaNormalize('آلِ عِمْرَان'),
        QuranPage.sureAramaNormalize('ال عمران'),
      );
      expect(
        QuranPage.sureAramaNormalize('الإِخْلَاص'),
        QuranPage.sureAramaNormalize('الاخلاص'),
      );
      expect(
        QuranPage.sureAramaNormalize('Âl-i İmran'),
        QuranPage.sureAramaNormalize('al-i imran'),
      );
      expect(
        QuranPage.sureAramaNormalize("Mü'minun"),
        QuranPage.sureAramaNormalize('muminun'),
      );
    });
  });

  group('Yaşam döngüsü sayfa kaydı flush', () {
    testWidgets(
      'Uygulama paused durumuna geçtiğinde bekleyen sayfa kaydı hemen diske yazılır ve zamanlayıcı iptal edilir',
      (tester) async {
        QuranPage.debugPdfDestekKontrolu = () async => false;

        await tester.pumpWidget(
          MaterialApp(
            home: QuranPage.dilIcin('tr'),
          ),
        );
        await tester.pumpAndSettle();

        final dynamic state = tester.state(find.byType(QuranPage));
        state.debugBekleyenSayfaKaydiBaslat(42, toplamSayfa: 664);

        expect(await StorageService.loadKuranSayfa(), 0);

        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pump();

        expect(await StorageService.loadKuranSayfa(), 42);

        await StorageService.saveKuranSayfa(99);
        await tester.pump(const Duration(milliseconds: 600));

        expect(await StorageService.loadKuranSayfa(), 99);
      },
    );
  });
}
