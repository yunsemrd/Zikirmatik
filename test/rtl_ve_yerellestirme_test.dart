import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/app.dart';
import 'package:zikirmatik/cities.dart';
import 'package:zikirmatik/kerahat_service.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/privacy_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/widgets/app_dialogs.dart';
import 'package:zikirmatik/widgets/app_drawer.dart';
import 'package:zikirmatik/widgets/home/dhikr_ring.dart';
import 'package:zikirmatik/widgets/home/home_header.dart';
import 'package:zikirmatik/widgets/home/kerahat_summary.dart';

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

  group('MyApp ve RTL yön yardımcıları', () {
    testWidgets(
      'ar, fa, ur dillerinde düzen LTR kalırken metinYonu RTL olur',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2800);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.reset);

        for (final dil in ['tr', 'en']) {
          LanguageManager.init(dil);
          expect(aktifDilSagdanSola, isFalse, reason: '$dil LTR olmalı');
          expect(metinYonu, TextDirection.ltr, reason: '$dil LTR olmalı');
        }

        await tester.pumpWidget(const MyApp());
        await tester.pump();

        for (final dil in ['ar', 'fa', 'ur']) {
          await LanguageManager.setLanguage(dil);
          await tester.pump();

          expect(aktifDilSagdanSola, isTrue, reason: '$dil RTL metin olmalı');
          expect(metinYonu, TextDirection.rtl, reason: '$dil RTL metin olmalı');

          final scaffoldCtx = tester.element(find.byType(Scaffold).first);
          expect(
            Directionality.of(scaffoldCtx),
            TextDirection.ltr,
            reason: '$dil dilinde uygulama düzeni LTR kalmalı',
          );
        }

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  });

  group('KerahatSummary RTL ve saat yönü', () {
    testWidgets(
      'ar dilinde saat aralıkları LTR kalır ve etiket aralığın solundadır',
      (tester) async {
        await LanguageManager.setLanguage('ar');
        const vakitler = {
          'Sunrise': '07:21',
          'Dhuhr': '11:56',
          'Maghrib': '16:20',
        };
        final kerahat = KerahatVakitleri.hesapla(vakitler);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Directionality(
                textDirection: TextDirection.ltr,
                child: KerahatSummary(
                  kerahat: kerahat,
                  vakitler: vakitler,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        final ciftler = [
          (ceviri('kerahat_sabah'), '07:21 – 08:06'),
          (ceviri('kerahat_ogle'), '11:11 – 11:56'),
          (ceviri('kerahat_aksam'), '15:35 – 16:20'),
        ];

        for (final (etiket, aralik) in ciftler) {
          final aralikFinder = find.text(aralik);
          final etiketFinder = find.text(etiket);
          expect(aralikFinder, findsOneWidget);
          expect(etiketFinder, findsOneWidget);

          final aralikWidget = tester.widget<Text>(aralikFinder);
          expect(aralikWidget.textDirection, TextDirection.ltr);

          final etiketDx = tester.getTopLeft(etiketFinder).dx;
          final aralikDx = tester.getTopLeft(aralikFinder).dx;
          expect(
            etiketDx,
            lessThan(aralikDx),
            reason:
                '$etiket ($etiketDx) saat aralığından ($aralikDx) solda olmalı',
          );
        }
      },
    );
  });

  group('HomeHeader RTL ve yerelleştirme', () {
    testWidgets(
      'ar dilinde BERLIN görünür, tarihte Batı rakamları olur ve menü solda kalır',
      (tester) async {
        await LanguageManager.setLanguage('ar');

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: const [Locale('ar'), Locale('tr'), Locale('en')],
            home: Scaffold(
              body: Directionality(
                textDirection: TextDirection.ltr,
                child: HomeHeader(
                  sehir: 'BERLİN',
                  onMenu: () {},
                  onCityTap: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('BERLIN'), findsOneWidget);
        expect(find.text('BERLİN'), findsNothing);

        final tarihText = tester.widgetList<Text>(find.byType(Text)).firstWhere(
              (t) =>
                  t.textDirection == TextDirection.rtl &&
                  t.data != null &&
                  t.data != 'BERLIN',
            );
        expect(tarihText.data, isNotNull);
        expect(RegExp(r'[0-9]').hasMatch(tarihText.data!), isTrue);
        expect(
            RegExp(r'[\u0660-\u0669\u06F0-\u06F9]').hasMatch(tarihText.data!),
            isFalse);

        final menuDx = tester.getTopLeft(find.byIcon(Icons.menu_rounded)).dx;
        expect(menuDx, greaterThanOrEqualTo(0));
        expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);
      },
    );
  });

  group('DhikrRing ve zikirAdiCevir', () {
    test(
        '18 dilde 4 varsayılan zikir boş olmayan çeviri döndürür ve özel zikirler korunur',
        () {
      const varsayilanlar = [
        'subhanallah',
        'elhamdulillah',
        'allahu ekber',
        'la ilahe illallah',
      ];

      for (final dil in dunyaDilleriMap.keys) {
        LanguageManager.init(dil);
        for (final z in varsayilanlar) {
          final cev = zikirAdiCevir(z);
          expect(cev.trim(), isNotEmpty, reason: '$dil -> $z boş olmamalı');
        }
        expect(zikirAdiCevir('ya sabur'), 'Ya sabur');
        expect(zikirAdiCevir('Özel Zikir'), 'Özel Zikir');
      }

      LanguageManager.init('tr');
      expect(zikirAdiCevir('allahu ekber'), 'Allahu ekber');
      LanguageManager.init('en');
      expect(zikirAdiCevir('allahu ekber'), 'Allahu Akbar');
      LanguageManager.init('ar');
      expect(zikirAdiCevir('allahu ekber'), 'الله أكبر');
    });

    testWidgets(
        'DhikrRing tr/en/ar dillerinde allahu ekber başlığını yerelleştirir',
        (tester) async {
      final beklenen = {
        'tr': 'Allahu ekber',
        'en': 'Allahu Akbar',
        'ar': 'الله أكبر',
      };

      for (final entry in beklenen.entries) {
        LanguageManager.init(entry.key);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: DhikrRing(
                  zikir: 'allahu ekber',
                  counter: 7,
                  onTap: () {},
                  onReset: () {},
                  onChange: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text(entry.value), findsOneWidget);
      }
    });
  });

  group('sehirAdiGoster ve ulkeAdiGoster', () {
    test(
        'BERLİN, LONDRA (LONDON) ve KAHİRE (CAIRO) parantezsiz tek isim gösterir',
        () {
      expect(sehirAdiGoster('BERLİN', 'tr'), 'BERLİN');
      expect(sehirAdiGoster('BERLİN', 'en'), 'BERLIN');
      expect(sehirAdiGoster('BERLİN', 'ar'), 'BERLIN');

      expect(sehirAdiGoster('LONDRA (LONDON)', 'tr'), 'LONDRA');
      expect(sehirAdiGoster('LONDRA (LONDON)', 'en'), 'LONDON');
      expect(sehirAdiGoster('LONDRA (LONDON)', 'ar'), 'LONDON');

      expect(sehirAdiGoster('KAHİRE (CAIRO)', 'tr'), 'KAHİRE');
      expect(sehirAdiGoster('KAHİRE (CAIRO)', 'en'), 'CAIRO');
      expect(sehirAdiGoster('KAHİRE (CAIRO)', 'ar'), 'CAIRO');

      expect(ulkeAdiGoster('MISIR (EGYPT)', 'tr'), 'MISIR');
      expect(ulkeAdiGoster('MISIR (EGYPT)', 'en'), 'EGYPT');
      expect(ulkeAdiGoster('MISIR (EGYPT)', 'ar'), 'EGYPT');
      expect(ulkeAdiGoster('ALMANYA (GERMANY)', 'tr'), 'ALMANYA');
      expect(ulkeAdiGoster('ALMANYA (GERMANY)', 'en'), 'GERMANY');
    });

    test('hiçbir şehir ve ülke gösteriminde tüm dillerde parantez görünmez',
        () {
      for (final dil in const ['tr', 'en', 'ar', 'de']) {
        for (final sehir in tumSehirler) {
          final gosterim = sehirAdiGoster(sehir, dil);
          expect(gosterim, isNotEmpty, reason: '$dil / $sehir');
          expect(
            gosterim.contains('(') || gosterim.contains(')'),
            isFalse,
            reason: '$dil dilinde $sehir -> "$gosterim" parantez içermemeli',
          );
        }
        for (final ulke in dunyaUlkeleri) {
          final gosterim = ulkeAdiGoster(ulke.ad, dil);
          expect(gosterim, isNotEmpty, reason: '$dil / ${ulke.ad}');
          expect(
            gosterim.contains('(') || gosterim.contains(')'),
            isFalse,
            reason:
                '$dil dilinde ${ulke.ad} -> "$gosterim" parantez içermemeli',
          );
        }
      }
    });
  });

  group('PrivacyPage RTL metin yönü', () {
    testWidgets(
        'PrivacyPage ar dilinde maddeler ve güncelleme metninde RTL kullanır',
        (tester) async {
      await LanguageManager.setLanguage('ar');

      await tester.pumpWidget(
        const MaterialApp(
          home: PrivacyPage(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final rtlTexts = tester
          .widgetList<Text>(find.byType(Text))
          .where((t) => t.textDirection == TextDirection.rtl)
          .toList();
      expect(rtlTexts.length, greaterThanOrEqualTo(3));
    });
  });

  group('AppDialogs.sehirSeciciAc yerelleştirme + ham anahtar', () {
    testWidgets(
        'sehirSeciciAc en/ar dillerinde BERLIN gösterir ama BERLİN döndürür',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      for (final dil in ['en', 'ar']) {
        await LanguageManager.setLanguage(dil);
        String? secilen;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => AppDialogs.sehirSeciciAc(
                    context: context,
                    seciliSehir: 'İSTANBUL',
                    onSehirSecildi: (s) => secilen = s,
                  ),
                  child: const Text('Ac'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Ac'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        await tester.enterText(find.byType(TextField), 'BERLIN');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final berlinFinder = find.text('BERLIN');
        expect(berlinFinder, findsAtLeastNWidgets(2));
        await tester.tap(berlinFinder.last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(secilen, 'BERLİN', reason: '$dil dilinde ham anahtar dönmeli');
      }
    });
  });

  group('AppDrawer şehir/Hicri takvim yerelleştirmesi', () {
    testWidgets(
      'en ve ar dillerinde AppDrawer BERLIN ve Batı rakamlı Hicri tarih gösterir, Hicri Takvim öğesi bulunmaz',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        const hamHicri = '١٥ رمضان ١٤٤٧';
        const batiHicri = '15 رمضان 1447';

        for (final dil in ['en', 'ar']) {
          await LanguageManager.setLanguage(dil);

          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey('app_$dil'),
              home: Scaffold(
                body: AppDrawer(
                  seciliSehir: 'BERLİN',
                  hicriTarih: hamHicri,
                  onSehirSec: () {},
                  onAyarlar: () {},
                ),
              ),
            ),
          );
          await tester.pump();

          final listScrollable = find.descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          );

          final sehirBaslik = find.descendant(
            of: find.byType(ListView),
            matching: find.text(ceviri('sehir')),
          );
          await tester.scrollUntilVisible(
            sehirBaslik,
            200,
            scrollable: listScrollable,
          );
          expect(
            find.descendant(
              of: find.byType(ListView),
              matching: find.text('BERLIN'),
            ),
            findsOneWidget,
            reason: '$dil dilinde Şehir satırı BERLIN göstermeli',
          );
          expect(find.textContaining('BERLİN'), findsNothing);

          expect(
            find.textContaining(batiHicri),
            findsOneWidget,
            reason: '$dil dilinde AppDrawer başlığı Batı rakamları göstermeli',
          );

          expect(
            find.descendant(
              of: find.byType(ListView),
              matching: find.text(
                dil == 'ar' ? 'التقويم الهجري' : 'Hijri Calendar',
              ),
            ),
            findsNothing,
            reason: '$dil dilinde Hicri Takvim satırı AppDrawer içinde bulunmamalı',
          );
        }
      },
    );
  });
}
