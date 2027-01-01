import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdfx/pdfx.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:zikirmatik/home_screen.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/notification_service.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/privacy_page.dart';
import 'package:zikirmatik/quran_page.dart';
import 'package:zikirmatik/quran_sureler.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/widgets/app_dialogs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late tz.Location oncekiKonum;

  setUpAll(() {
    tz_data.initializeTimeZones();
    oncekiKonum = tz.local;
  });

  setUp(() async {
    StorageService.debugReset();
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    LanguageManager.init('tr');
  });

  tearDown(() {
    StorageService.debugReset();
    PrayerService.debugResetCaches();
    LanguageManager.init('tr');
    tz.setLocalLocation(oncekiKonum);
  });

  group('Bug 1: QuranPage cüz/sure başlangıç sayfaları ve göstergeler', () {
    test('1..30 cüz başlangıç sayfaları kesin artan ve 1..664 aralığındadır', () {
      final harita = QuranPage.cuzBaslangicSayfalari;
      expect(harita.length, 30);
      expect(harita.keys.toList(), List.generate(30, (i) => i + 1));
      expect(harita[1], 1);

      final sayfalar = harita.values.toList();
      expect(sayfalar.toSet().length, 30);

      for (final sayfa in sayfalar) {
        expect(sayfa, inInclusiveRange(1, 664));
      }

      for (var i = 0; i < sayfalar.length - 1; i++) {
        expect(
          sayfalar[i] < sayfalar[i + 1],
          isTrue,
          reason: 'Cüz ${i + 1} (${sayfalar[i]}) < Cüz ${i + 2} (${sayfalar[i + 1]}) olmalı',
        );
      }
    });

    test('Cüz 2/3 (Bakara) ve Cüz 5/6 (Nisa) farklı ve doğru aralıklardadır', () {
      final cuz2 = QuranPage.cuzBaslangicSayfalari[2]!;
      final cuz3 = QuranPage.cuzBaslangicSayfalari[3]!;
      final cuz5 = QuranPage.cuzBaslangicSayfalari[5]!;
      final cuz6 = QuranPage.cuzBaslangicSayfalari[6]!;

      expect(cuz2, inInclusiveRange(1, 48));
      expect(cuz3, inInclusiveRange(1, 48));
      expect(cuz2 < cuz3, isTrue);

      expect(cuz5, inInclusiveRange(77, 105));
      expect(cuz6, inInclusiveRange(77, 105));
      expect(cuz5 < cuz6, isTrue);
    });

    test('cuzBulForSayfa tüm 1..30 cüzleri sınırlarıyla eksiksiz döndürür', () {
      expect(QuranPage.cuzBulForSayfa(-5), 1);
      expect(QuranPage.cuzBulForSayfa(0), 1);
      expect(QuranPage.cuzBulForSayfa(1), 1);

      for (var cuz = 2; cuz <= 30; cuz++) {
        final baslangic = QuranPage.cuzBaslangicSayfalari[cuz]!;
        expect(QuranPage.cuzBulForSayfa(baslangic - 1), cuz - 1);
        expect(QuranPage.cuzBulForSayfa(baslangic), cuz);
      }

      expect(QuranPage.cuzBulForSayfa(664), 30);
      expect(QuranPage.cuzBulForSayfa(770), 30);

      final bulunanlar = <int>{};
      var oncekiCuz = 1;
      for (var sayfa = 1; sayfa <= 664; sayfa++) {
        final cuz = QuranPage.cuzBulForSayfa(sayfa);
        expect(cuz >= oncekiCuz, isTrue);
        oncekiCuz = cuz;
        bulunanlar.add(cuz);
      }
      expect(bulunanlar, {for (var i = 1; i <= 30; i++) i});
    });

    test('sureListesi 114 sureyi 1..663 aralığında ve kuranSureAdlari ile birebir eşleşir', () {
      final sureler = QuranPage.sureListesi;
      expect(sureler.length, 114);
      expect(sureler.keys.toList(), kuranSureAdlari.keys.toList());

      final sayfalar = sureler.values.toList();
      for (final sayfa in sayfalar) {
        expect(sayfa, inInclusiveRange(1, 663));
      }
      for (var i = 0; i < sayfalar.length - 1; i++) {
        expect(sayfalar[i] <= sayfalar[i + 1], isTrue);
      }

      expect(sureler['Fatiha'], 1);
      expect(sureler['Bakara'], 1);
      expect(sureler['Âl-i İmran'], 49);
      expect(sureler['Nisa'], 77);
      expect(sureler['Nebe'], 632);
      expect(sureler['İhlas'], 663);
      expect(sureler['Felak'], 663);
      expect(sureler['Nas'], 663);
    });

    test('aktifSureIndexForSayfa çoklu sure sayfalarını ve devam sayfalarını doğru çözer', () {
      expect(QuranPage.aktifSureIndexForSayfa(-1), 0);
      expect(QuranPage.aktifSureIndexForSayfa(0), 0);
      expect(QuranPage.aktifSureIndexForSayfa(1), 0);
      expect(QuranPage.aktifSureIndexForSayfa(1, seciliSureIndex: 1), 1);
      expect(QuranPage.aktifSureIndexForSayfa(2), 1);
      expect(QuranPage.aktifSureIndexForSayfa(48), 1);
      expect(QuranPage.aktifSureIndexForSayfa(49), 2);
      expect(QuranPage.aktifSureIndexForSayfa(663), 111);
      expect(QuranPage.aktifSureIndexForSayfa(663, seciliSureIndex: 113), 113);
      expect(QuranPage.aktifSureIndexForSayfa(664), 113);
      expect(QuranPage.aktifSureIndexForSayfa(770), 113);
    });

    test('sayfaSinirla ve gecerliYerImleri eski 770 sayfalık veriyi 664 sınırına çeker', () {
      expect(QuranPage.sayfaSinirla(770, 664), 1);
      expect(QuranPage.sayfaSinirla(665, 664), 1);
      expect(QuranPage.sayfaSinirla(0, 664), 1);
      expect(QuranPage.sayfaSinirla(-3, 664), 1);
      expect(QuranPage.sayfaSinirla(48, 664), 48);
      expect(QuranPage.sayfaSinirla(664, 664), 664);

      expect(
        QuranPage.gecerliYerImleri([0, 1, 48, 664, 665, 770], 664),
        {1, 48, 664},
      );
    });
  });

  group('Bug 2: QuranPage mounted / dispose güvenliği', () {
    testWidgets('QuranPage oluşturulup hata fırlatmadan dispose edilir', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: QuranPage(
            pdfAsset: 'assets/turkcequran.pdf',
            baslik: 'Kuran',
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Eski yüksek sayfa ve yer imi kayıtları varken QuranPage hata fırlatmaz', (tester) async {
      await StorageService.saveKuranSayfa(770);
      await StorageService.saveKuranYerImleri([1, 664, 770]);

      await tester.pumpWidget(
        const MaterialApp(
          home: QuranPage(
            pdfAsset: 'assets/turkcequran.pdf',
            baslik: 'Kuran',
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'PDF desteklenmeyen platformda (ör. Linux) hata görünümü gösterir ve hata fırlatmaz',
      (tester) async {
        QuranPage.debugPdfDestekKontrolu = () async => false;
        addTearDown(() => QuranPage.debugPdfDestekKontrolu = hasPdfSupport);

        await tester.pumpWidget(
          const MaterialApp(
            home: QuranPage(
              pdfAsset: 'assets/turkcequran.pdf',
              baslik: 'Kuran',
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.byType(PdfView), findsNothing);
        expect(find.text(ceviri('kuran_yuklenemedi')), findsAtLeastNWidgets(1));

        await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Bug 3 & 4 & 9: NotificationService dil imzası ve Cuma-Öğle planı', () {
    test('bildirimImzasi dil değiştiğinde değişir', () {
      final istanbul = tz.getLocation('Europe/Istanbul');
      final gun = tz.TZDateTime(istanbul, 2026, 11, 13, 10, 0);
      const vakitler = <String, dynamic>{
        'Fajr': '06:00',
        'Sunrise': '07:30',
        'Dhuhr': '13:00',
        'Asr': '15:30',
        'Maghrib': '18:00',
        'Isha': '19:30',
        '_timezone': 'Europe/Istanbul',
      };

      LanguageManager.init('tr');
      final imzaTr = NotificationService.bildirimImzasi(
        vakitler,
        gun,
        planlamaModu: AndroidScheduleMode.exactAllowWhileIdle,
      );

      LanguageManager.init('en');
      final imzaEn = NotificationService.bildirimImzasi(
        vakitler,
        gun,
        planlamaModu: AndroidScheduleMode.exactAllowWhileIdle,
      );

      LanguageManager.init('ar');
      final imzaAr = NotificationService.bildirimImzasi(
        vakitler,
        gun,
        planlamaModu: AndroidScheduleMode.exactAllowWhileIdle,
      );

      expect(imzaTr, isNot(imzaEn));
      expect(imzaEn, isNot(imzaAr));
      expect(imzaTr.endsWith('|tr|exact'), isTrue);
      expect(imzaEn.endsWith('|en|exact'), isTrue);
    });

    test('Cuma günü Öğle bildirimi Cuma ile çakışmaz, yarına kayar', () async {
      final istanbul = tz.getLocation('Europe/Istanbul');
      tz.setLocalLocation(istanbul);
      await StorageService.saveCumaBildirimi(true);

      final simdi = tz.TZDateTime(istanbul, 2026, 11, 13, 10, 0);
      const vakitler = <String, dynamic>{
        'Fajr': '06:00',
        'Sunrise': '07:30',
        'Dhuhr': '13:00',
        'Asr': '15:30',
        'Maghrib': '18:00',
        'Isha': '19:30',
      };

      final plan = NotificationService.bildirimPlaniniHesapla(
        vakitler,
        konum: istanbul,
        konumSimdi: simdi,
        simdi: simdi,
      );

      final ogle = plan.vakitPlanlari.singleWhere((p) => p.index == 2);
      expect(plan.cumaZamani, tz.TZDateTime(istanbul, 2026, 11, 13, 13, 0));
      expect(ogle.zaman, tz.TZDateTime(istanbul, 2026, 11, 14, 13, 0));
    });
  });

  group('Bug 5: bildirimSecenekleriGoster özel sessiz saat aralığı', () {
    testWidgets('Sabit 23:00 - 06:00 yerine kayıtlı sessiz aralığı gösterir',
        (tester) async {
      await StorageService.saveSessizSaatler(true);
      await StorageService.saveSessizAraligi(22 * 60 + 15, 5 * 60 + 45);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => AppDialogs.bildirimSecenekleriGoster(context),
                child: const Text('Ac'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Ac'));
      await tester.pumpAndSettle();

      final sheetScrollable = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.textContaining('22:15 – 05:45'),
        200,
        scrollable: sheetScrollable,
      );

      expect(find.textContaining('22:15 – 05:45'), findsOneWidget);
      expect(find.textContaining('23:00 – 06:00'), findsNothing);
    });
  });

  group('Bug 6: bildirimSecenekleriGoster sadeleştirilmiş seçenekler ve sessiz saatler',
      () {
    testWidgets(
        'Sadeleştirilmiş bildirim sheeti yeni başlıkları, alarmlari_yenile ve sessiz aralığı gösterir; test düğmelerini gizler',
        (tester) async {
      await StorageService.saveSessizSaatler(true);
      await StorageService.saveSessizAraligi(22 * 60 + 30, 6 * 60 + 15);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => AppDialogs.bildirimSecenekleriGoster(
                  context,
                  vakitler: const {'Fajr': '05:30', 'Dhuhr': '13:00'},
                ),
                child: const Text('Ac'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Ac'));
      await tester.pumpAndSettle();

      expect(find.text(ceviri('bildirim_secenekleri')), findsOneWidget);
      expect(find.text(ceviri('bildirim_secenekleri_alt')), findsOneWidget);

      final sheetScrollable = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('22:30'),
        200,
        scrollable: sheetScrollable,
      );
      expect(find.text('22:30'), findsOneWidget);
      expect(find.text('06:15'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text(ceviri('simdi_at')),
        200,
        scrollable: sheetScrollable,
      );
      expect(find.text(ceviri('alarmlari_yenile')), findsOneWidget);
      expect(find.text(ceviri('simdi_at')), findsOneWidget);
      expect(find.text('10 saniye sonra bildirim at'), findsNothing);
      expect(find.text('${ceviri('vakitler')} (1-6 dk)'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('Bug 7: HomeScreen dispose WakelockPlus kanal hatası fırlatmaz', () {
    testWidgets('MyHomePage dispose sırasında yakalanmamış hata fırlatmaz',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MyHomePage(title: 'Zikirmatik'),
        ),
      );
      await tester.pump();

      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('Bug 8: PrayerService Türkiye UTC+3 saat yardımcısı', () {
    test('UTC gece yarısı civarında (22:30 UTC) ertesi Türkiye gününü döndürür',
        () {
      final utc = DateTime.utc(2026, 11, 15, 22, 30);
      final tr = PrayerService.turkiyeSimdi(utc);

      expect(tr.year, 2026);
      expect(tr.month, 11);
      expect(tr.day, 16);
      expect(tr.hour, 1);
      expect(tr.minute, 30);
    });
  });

  group('Bug 10: 18 dilde 114 sure adı ve PrivacyPage yerelleştirmesi', () {
    test('Tüm 18 dilde 114 sure adı eksiksizdir ve Türkçeye düşmez', () {
      expect(kuranSureAdlari.length, 114);
      final diller = dunyaDilleriMap.keys.toList();
      expect(diller.length, 18);

      for (final dil in diller) {
        var trdenFarkliSayisi = 0;
        for (final sureTr in kuranSureAdlari.keys) {
          final ceviriler = kuranSureAdlari[sureTr]!;
          expect(
            ceviriler.containsKey(dil),
            isTrue,
            reason: '$sureTr için $dil anahtarı eksik',
          );
          final ad = ceviriler[dil]!.trim();
          expect(ad, isNotEmpty, reason: '$sureTr.$dil boş');

          final trAd = ceviriler['tr']!.trim();
          if (ad != trAd) {
            trdenFarkliSayisi++;
          }
          if (const {'ar', 'ru', 'kk', 'fa', 'ur'}.contains(dil)) {
            expect(
              ad,
              isNot(trAd),
              reason: '$sureTr.$dil Türkçe bırakılmış',
            );
          }
        }
        if (dil != 'tr') {
          expect(
            trdenFarkliSayisi,
            greaterThan(50),
            reason: '$dil dili Türkçeye düşmüş görünüyor',
          );
        }
      }
    });

    test('Tüm 18 dilde PrivacyPage 6 gizlilik maddesi ve son güncelleme eksiksizdir',
        () {
      final trMaddeler = PrivacyPage.maddelerForDil('tr');
      final enMaddeler = PrivacyPage.maddelerForDil('en');
      final trGuncelleme = PrivacyPage.sonGuncellemeForDil('tr');
      final enGuncelleme = PrivacyPage.sonGuncellemeForDil('en');

      expect(trMaddeler.length, 6);
      expect(trGuncelleme.trim(), isNotEmpty);

      for (final dil in dunyaDilleriMap.keys) {
        final maddeler = PrivacyPage.maddelerForDil(dil);
        final guncelleme = PrivacyPage.sonGuncellemeForDil(dil).trim();

        expect(maddeler.length, 6, reason: '$dil için 6 madde olmalı');
        expect(guncelleme, isNotEmpty, reason: '$dil son güncelleme boş');

        if (dil != 'tr') {
          expect(guncelleme, isNot(trGuncelleme), reason: '$dil son güncelleme TR kalmış');
        }
        if (dil != 'en') {
          expect(guncelleme, isNot(enGuncelleme), reason: '$dil son güncelleme EN kalmış');
        }

        for (var i = 0; i < 6; i++) {
          final m = maddeler[i];
          expect(m.baslik.trim(), isNotEmpty, reason: '$dil madde $i başlık boş');
          expect(m.aciklama.trim(), isNotEmpty, reason: '$dil madde $i açıklama boş');

          if (dil != 'tr') {
            expect(m.aciklama, isNot(trMaddeler[i].aciklama),
                reason: '$dil madde $i açıklama TR kalmış');
          }
          if (dil != 'en') {
            expect(m.aciklama, isNot(enMaddeler[i].aciklama),
                reason: '$dil madde $i açıklama EN kalmış');
          }
        }
      }
    });

    test('PrivacyPage sürüm kontrolü maddesi içermez ve Konum Kullanımı api.aladhan.com içerir',
        () {
      for (final dil in dunyaDilleriMap.keys) {
        final maddeler = PrivacyPage.maddelerForDil(dil);
        expect(
          maddeler.length,
          6,
          reason: '$dil için 6 madde olmalı',
        );
        expect(
          maddeler[2].aciklama.contains('api.aladhan.com'),
          isTrue,
          reason: '$dil Konum Kullanımı api.aladhan.com içermeli',
        );
        for (final madde in maddeler) {
          expect(
            madde.aciklama.contains('api.github.com'),
            isFalse,
            reason: '$dil içinde sürüm kontrolü/GitHub Releases maddesi kalmamalı',
          );
        }
      }
    });
  });

  group('Migrasyon temizliği', () {
    test(
      'ayar_sadelestirme_v4 migrasyonu eski hatim anahtarlarini temizler',
      () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('ayar_sadelestirme_v1', true);
        await prefs.setBool('ayar_sadelestirme_v2', true);
        await prefs.setBool('ayar_sadelestirme_v3', true);
        await prefs.remove('ayar_sadelestirme_v4');
        await prefs.setStringList('hatim_okunan_cuzler', ['15', '3', '30']);
        await prefs.setInt('hatim_tamamlanan_sayi', 4);

        await StorageService.reload();
        expect(prefs.getBool('ayar_sadelestirme_v4'), isTrue);
        expect(prefs.getStringList('hatim_okunan_cuzler'), isNull);
        expect(prefs.getInt('hatim_tamamlanan_sayi'), isNull);
      },
    );
  });
}
