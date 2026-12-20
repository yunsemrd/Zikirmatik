import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_takip_servisi.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/notification_service.dart';
import 'package:zikirmatik/quran_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/home/dhikr_ring.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    StorageService.debugReset();
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    LanguageManager.init('tr');
  });

  tearDown(() {
    StorageService.debugReset();
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  group('AppTheme.olustur', () {
    test('ayni tema rengi icin onbellekten identical ornek dondurur', () {
      final ilk = AppTheme.olustur(temaRengi: 'altin');
      final ikinci = AppTheme.olustur(temaRengi: 'altin');

      expect(identical(ilk, ikinci), isTrue);
    });

    test('tema rengi degistiginde AppColors.gold guncellenir', () {
      AppTheme.olustur(temaRengi: 'zumrut');
      expect(AppColors.gold, AppColors.temaRenkleri['zumrut']!.vurgu);

      AppTheme.olustur(temaRengi: 'safir');
      expect(AppColors.gold, AppColors.temaRenkleri['safir']!.vurgu);
    });

    test('textMuted ve colorScheme.onError kontrast degerleri dogrudur', () {
      final tema = AppTheme.olustur(temaRengi: 'altin');

      expect(AppColors.textMuted, const Color(0xFF8E8E8E));
      expect(tema.colorScheme.onError, AppColors.background);
    });
  });

  group('StorageService', () {
    test('saveSessizAraligi sinir disi degerleri 0 ve 1439 araligina kirpar', () async {
      await StorageService.saveSessizAraligi(-10, 2000);

      expect(StorageService.sessizBaslangicDakika(), 0);
      expect(StorageService.sessizBitisDakika(), 1439);
    });

    test('saveVakitHatirlatmaDakika degeri 0 ile 120 araligina kirpar', () async {
      await StorageService.saveVakitHatirlatmaDakika(-5);
      expect(StorageService.vakitHatirlatmaDakika(), 0);

      await StorageService.saveVakitHatirlatmaDakika(999);
      expect(StorageService.vakitHatirlatmaDakika(), 120);
    });

    test('saveVakitHatirlatmaFor gecersiz indeksleri guvenle yoksayar', () async {
      await StorageService.saveVakitHatirlatmaFor(0, 15);
      await StorageService.saveVakitHatirlatmaFor(-1, 10);
      await StorageService.saveVakitHatirlatmaFor(6, 10);

      final kayitli = StorageService.vakitHatirlatmalariSync();
      expect(kayitli, equals(<int, int>{0: 15}));
    });

    test('resmiHicri gecersiz ISO tarihlerini saveResmiHicri ve ham veride reddeder', () async {
      await StorageService.saveResmiHicri(
        iso: '2026-02-31',
        gun: 15,
        ay: 8,
        yil: 1447,
      );
      expect(StorageService.resmiHicri(), isNull);

      await StorageService.saveResmiHicri(
        iso: 'abcd-ef-gh',
        gun: 15,
        ay: 8,
        yil: 1447,
      );
      expect(StorageService.resmiHicri(), isNull);

      for (final bozukTarih in ['2026-02-31', 'abcd-ef-gh']) {
        StorageService.debugReset();
        SharedPreferences.setMockInitialValues({
          'resmi_hicri_tarih': '$bozukTarih|15|8|1447',
        });
        await StorageService.init();

        expect(StorageService.resmiHicri(), isNull, reason: bozukTarih);
      }
    });

    test('v7 migrasyonu kaldirilan hesaplama anahtarlarini ve bildirim imzasini siler', () async {
      StorageService.debugReset();
      SharedPreferences.setMockInitialValues({
        'ayar_sadelestirme_v1': true,
        'ayar_sadelestirme_v2': true,
        'ayar_sadelestirme_v3': true,
        'ayar_sadelestirme_v4': true,
        'ayar_sadelestirme_v5': true,
        'ayar_sadelestirme_v6': true,
        'hesaplama_yuksek_enlem': 1,
        'hesaplama_yontemi': 13,
        'hesaplama_mezhep': 1,
        'hicri_kaydirma': 1,
        'son_bildirim_imzasi': 'eski-imza',
      });
      await StorageService.init();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('ayar_sadelestirme_v7'), isTrue);
      expect(prefs.containsKey('hesaplama_yuksek_enlem'), isFalse);
      expect(prefs.containsKey('hesaplama_yontemi'), isFalse);
      expect(prefs.containsKey('hesaplama_mezhep'), isFalse);
      expect(prefs.containsKey('hicri_kaydirma'), isFalse);
      expect(prefs.containsKey('son_bildirim_imzasi'), isFalse);
    });

    test('saveKapaliVakitler girdi kumesinin await oncesi kopyasini alir', () async {
      final kapali = <int>{1, 3};
      final islem = StorageService.saveKapaliVakitler(kapali);
      kapali.add(5);
      kapali.remove(1);
      await islem;

      expect(StorageService.kapaliVakitlerSync(), equals(<int>{1, 3}));
    });
  });

  group('QuranPage', () {
    test('sureAramaNormalize Farsca ve Urduca harfleri normalize eder', () {
      expect(QuranPage.sureAramaNormalize('\u06CC'), 'ي');
      expect(QuranPage.sureAramaNormalize('\u06A9'), 'ك');
      expect(QuranPage.sureAramaNormalize('\u06D5'), 'ه');
      expect(QuranPage.sureAramaNormalize('\u06C1'), 'ه');
    });

    test('renderMaxBoyutHesapla beklenen boyutlari dondurur', () {
      expect(QuranPage.renderMaxBoyutHesapla(360, 3), 1620.0);
      expect(QuranPage.renderMaxBoyutHesapla(200, 2), 1600.0);
      expect(QuranPage.renderMaxBoyutHesapla(1200, 2), 2400.0);
    });
  });

  group('DhikrRing', () {
    testWidgets(
      'ScaleTransition kullanir, butonlar en az 48x48 ve dar ekranda tasmaz',
      (tester) async {
        tester.view.physicalSize = const Size(320, 480);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.olustur(),
            home: Scaffold(
              body: Center(
                child: DhikrRing(
                  zikir: 'subhanallah',
                  counter: 12,
                  onTap: () {},
                  onReset: () {},
                  onChange: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(
          find.descendant(
            of: find.byType(DhikrRing),
            matching: find.byType(ScaleTransition),
          ),
          findsWidgets,
        );

        final resetButon = find.ancestor(
          of: find.byIcon(Icons.refresh_rounded),
          matching: find.bySubtype<ButtonStyleButton>(),
        );
        final degistirButon = find.ancestor(
          of: find.byIcon(Icons.sync_rounded),
          matching: find.bySubtype<ButtonStyleButton>(),
        );

        final resetBoyut = tester.getSize(resetButon);
        final degistirBoyut = tester.getSize(degistirButon);
        expect(resetBoyut.width, greaterThanOrEqualTo(48));
        expect(resetBoyut.height, greaterThanOrEqualTo(48));
        expect(degistirBoyut.width, greaterThanOrEqualTo(48));
        expect(degistirBoyut.height, greaterThanOrEqualTo(48));
      },
    );
  });

  group('NotificationService.detaylar', () {
    test('alarm kategori, public gorunurluk ve alarm ses kullanimi ayarlar', () {
      final android = NotificationService.detaylar().android;

      expect(android?.category, AndroidNotificationCategory.alarm);
      expect(android?.visibility, NotificationVisibility.public);
      expect(android?.audioAttributesUsage, AudioAttributesUsage.alarm);
    });
  });

  group('BirakmaTakibi.toJson', () {
    test('baslangicZamani UTC Z ile biter ve gecersiz maliyet 0.0 olur', () {
      final nanTakip = BirakmaTakibi(
        spotId: 'sigara',
        baslangicZamani: DateTime(2026, 5, 10, 14, 30),
        gunlukMaliyet: double.nan,
      );
      final nanJson = nanTakip.toJson();

      expect((nanJson['baslangicZamani'] as String).endsWith('Z'), isTrue);
      expect(nanJson['gunlukMaliyet'], 0.0);

      final negatifTakip = BirakmaTakibi(
        spotId: 'seker',
        baslangicZamani: DateTime(2026, 5, 10, 14, 30),
        gunlukMaliyet: -25.5,
      );
      final negatifJson = negatifTakip.toJson();

      expect((negatifJson['baslangicZamani'] as String).endsWith('Z'), isTrue);
      expect(negatifJson['gunlukMaliyet'], 0.0);
    });
  });
}
