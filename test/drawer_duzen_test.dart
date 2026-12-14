import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/esmaul_husna_page.dart';
import 'package:zikirmatik/home_screen.dart';
import 'package:zikirmatik/kamu_spotu_page.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/quran_page.dart';
import 'package:zikirmatik/ramazan_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/app_drawer.dart';
import 'package:zikirmatik/widgets/app_drawer_host.dart';

Widget _drawerOlustur({
  VoidCallback? onAyarlar,
  VoidCallback? onRamazan,
  ValueChanged<String>? onEsmaSecildi,
  String seciliSehir = 'İstanbul',
  String hicriTarih = '15 Ramazan 1447',
}) {
  return AppDrawer(
    seciliSehir: seciliSehir,
    hicriTarih: hicriTarih,
    onSehirSec: () {},
    onAyarlar: onAyarlar ?? () {},
    onRamazan: onRamazan,
    onEsmaSecildi: onEsmaSecildi,
  );
}

Future<void> _drawerAc(
  WidgetTester tester, {
  required Widget drawer,
  double yaziOlcegi = 1.0,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(yaziOlcegi),
          ),
          child: child!,
        );
      },
      home: Scaffold(
        drawer: drawer,
        body: const SizedBox.shrink(),
      ),
    ),
  );
  await tester.pumpAndSettle();

  final scaffoldState = tester.state<ScaffoldState>(find.byType(Scaffold));
  scaffoldState.openDrawer();
  await tester.pumpAndSettle();
}

Finder _drawerScrollable() {
  return find
      .descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      )
      .first;
}

Future<void> _drawerKaydirVeBul(WidgetTester tester, Finder hedef) async {
  if (hedef.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      hedef,
      200,
      scrollable: _drawerScrollable(),
    );
  }
  await tester.ensureVisible(hedef);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory geciciPaketDizini;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    PrayerService.debugResetCaches();
    geciciPaketDizini = Directory.systemTemp.createTempSync('drawer_test_');
    PrayerService.debugPaketDiziniGetir = () async => geciciPaketDizini;
    PrayerService.httpClient = MockClient((_) async => http.Response('offline', 404));
    await StorageService.init();
    LanguageManager.init('tr');
  });

  tearDown(() {
    PrayerService.httpClient = http.Client();
    PrayerService.debugResetCaches();
    if (geciciPaketDizini.existsSync()) {
      geciciPaketDizini.deleteSync(recursive: true);
    }
    LanguageManager.init('tr');
  });

  group('AppDrawer düzen ve kontrat testleri', () {
    testWidgets(
      'Kaldırılan öğeler ve Diğer Özellikler butonu AppDrawer içinde yer almaz',
      (tester) async {
        await _drawerAc(tester, drawer: _drawerOlustur());

        final anaDrawerdaOlmamali = [
          ceviri('sifirla'),
          ceviri('degistir'),
          ceviri('vakitler'),
          'Kaza Namazları',
          'Kaza',
          "Kur'an-ı Kerim (İngilizce)",
          'Yakındaki Camiler',
          'Nearby Mosques',
          'İslami Rehber & Soru-Cevap',
          'Islamic Guide & Q&A',
          'Aylık İmsakiye',
          'Hicri Takvim',
          'Namaz & Abdest Rehberi',
          'Hatim & 30 Cüz',
          'Ayetler',
          'Dualar',
          'Duas',
        ];

        for (final metin in anaDrawerdaOlmamali) {
          expect(
            find.text(metin),
            findsNothing,
            reason: '$metin öğesi AppDrawer içinde bulunmamalı',
          );
        }
        expect(find.byKey(const Key('drawer_diger_ozellikler_buton')), findsNothing);

        final scrollable = _drawerScrollable();
        for (var i = 0; i < 3; i++) {
          await tester.drag(scrollable, const Offset(0, -400));
          await tester.pumpAndSettle();
          for (final metin in anaDrawerdaOlmamali) {
            expect(
              find.text(metin),
              findsNothing,
              reason:
                  'Kaydırma sonrası $metin öğesi AppDrawer içinde bulunmamalı',
            );
          }
          expect(find.byKey(const Key('drawer_diger_ozellikler_buton')), findsNothing);
        }

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Drawer performans yapılandırması: elevation=0 ve Clip.none kullanılır',
      (tester) async {
        await _drawerAc(tester, drawer: _drawerOlustur());

        final drawer = tester.widget<Drawer>(find.byType(Drawer));
        expect(drawer.elevation, 0);
        expect(drawer.clipBehavior, Clip.none);
        expect(find.byType(BackdropFilter), findsNothing);
      },
    );

    testWidgets(
      'Sabit alt barda drawer_ayarlar_buton, drawer_github_buton ve v${AppDrawer.mevcutSurum} kaydırmadan görünür; Ayarlar tıklanınca onAyarlar çağrılır',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        var ayarlarCagrildi = false;
        await _drawerAc(
          tester,
          drawer: _drawerOlustur(
            onAyarlar: () => ayarlarCagrildi = true,
          ),
        );

        final ayarlarButon = find.byKey(const Key('drawer_ayarlar_buton'));
        final githubButon = find.byKey(const Key('drawer_github_buton'));
        final surumRozeti = find.text('v${AppDrawer.mevcutSurum}');

        expect(ayarlarButon, findsOneWidget);
        expect(githubButon, findsOneWidget);
        expect(surumRozeti, findsOneWidget);

        expect(tester.getBottomLeft(ayarlarButon).dy, lessThanOrEqualTo(640));
        expect(tester.getBottomLeft(githubButon).dy, lessThanOrEqualTo(640));
        expect(tester.getBottomLeft(surumRozeti).dy, lessThanOrEqualTo(640));

        await tester.tap(ayarlarButon);
        await tester.pumpAndSettle();

        expect(ayarlarCagrildi, isTrue);
        expect(find.byType(AppDrawer), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Kaldırılan zikir hedefi, zikir programları ve istatistik öğeleri drawer içinde yer almaz',
      (tester) async {
        await _drawerAc(tester, drawer: _drawerOlustur());

        for (final etiket in [
          'Zikir Hedefi',
          'Zikir Programları',
          'İstatistikler',
        ]) {
          expect(
            find.text(etiket),
            findsNothing,
            reason: '$etiket öğesi AppDrawer içinde bulunmamalı',
          );
        }
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AppDrawer 7 aktif öğeyi, Konum başlığını ve Hicri tarihi içerir; Ramazan & İmsakiye ile Kamu Spotu açılır',
      (tester) async {
        await _drawerAc(tester, drawer: _drawerOlustur());

        expect(find.text('Konum'), findsOneWidget);
        expect(find.text('Konum & Takvim'), findsNothing);
        expect(find.text("Kur'an & Zikir"), findsOneWidget);
        expect(find.text('15 Ramazan 1447'), findsOneWidget);

        for (final baslik in [
          ceviri('sehir'),
          ceviri('kible'),
          ceviri('kuran'),
          ceviri('esmaul_husna'),
          ceviri('namaz_tesbihati'),
          'Ramazan & İmsakiye',
          'Kamu Spotu',
        ]) {
          final oge = find.descendant(
            of: find.byType(ListView),
            matching: find.text(baslik),
          );
          await _drawerKaydirVeBul(tester, oge);
          expect(
            oge,
            findsOneWidget,
            reason: '$baslik öğesi AppDrawer içinde bulunmalı',
          );
        }

        final kamuSpotu = find.byKey(const Key('drawer_kamu_spotu'));
        await _drawerKaydirVeBul(tester, kamuSpotu);
        await tester.tap(kamuSpotu);
        await tester.pumpAndSettle();
        expect(find.byType(KamuSpotuPage), findsOneWidget);

        Navigator.of(tester.element(find.byType(KamuSpotuPage))).pop();
        await tester.pumpAndSettle();
        LanguageManager.init('en');
        await _drawerAc(tester, drawer: _drawerOlustur());
        expect(find.text('Location'), findsOneWidget);
        expect(find.text('Location & Calendar'), findsNothing);
        expect(find.text('15 Ramazan 1447'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'HomeScreen üzerinde AppDrawer üzerinden EsmaulHusnaPage ve RamazanPage (Aylık İmsakiye sekmesi dahil) açılır',
      (tester) async {
        await StorageService.saveCity('İSTANBUL');
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: const MyHomePage(title: 'Zikirmatik'),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        AppDrawerHostState drawerState() =>
            tester.state<AppDrawerHostState>(find.byType(AppDrawerHost));

        drawerState().openDrawer();
        await tester.pumpAndSettle();
        expect(find.byType(AppDrawer), findsOneWidget);

        final esmaOge = find.descendant(
          of: find.byType(AppDrawer),
          matching: find.text(ceviri('esmaul_husna')),
        );
        await _drawerKaydirVeBul(tester, esmaOge);
        await tester.tap(esmaOge);
        await tester.pumpAndSettle();
        expect(find.byType(EsmaulHusnaPage), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();
        drawerState().openDrawer();
        await tester.pumpAndSettle();

        final ramazanOge = find.byKey(const Key('drawer_ramazan_imsakiye'));
        await _drawerKaydirVeBul(tester, ramazanOge);
        await tester.tap(ramazanOge);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(RamazanPage), findsOneWidget);
        expect(find.byKey(const Key('ramazan_sekme_ramazan')), findsOneWidget);
        expect(find.byKey(const Key('ramazan_sekme_imsakiye')), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 500));
      },
    );

    testWidgets(
      'Tek Kur\'an girişi İngilizce iken İngilizce PDF ile QuranPage açar',
      (tester) async {
        LanguageManager.init('en');
        await _drawerAc(tester, drawer: _drawerOlustur());

        final kuran = find.descendant(
          of: find.byType(ListView),
          matching: find.text(ceviri('kuran')),
        );
        await _drawerKaydirVeBul(tester, kuran);
        expect(kuran, findsOneWidget);

        await tester.tap(kuran);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final sayfa = tester.widget<QuranPage>(find.byType(QuranPage));
        expect(sayfa.surum, QuranSurum.ingilizce);
        expect(sayfa.pdfAsset, 'assets/Kuran_Ingilizce_Duzeltilmis_Final.pdf');
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 600));
      },
    );

    testWidgets(
      'Tek Kur\'an girişi Arapça iken Arapça PDF ile QuranPage açar',
      (tester) async {
        LanguageManager.init('ar');
        await _drawerAc(tester, drawer: _drawerOlustur());

        final kuran = find.descendant(
          of: find.byType(ListView),
          matching: find.text(ceviri('kuran')),
        );
        await _drawerKaydirVeBul(tester, kuran);
        expect(kuran, findsOneWidget);

        await tester.tap(kuran);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final sayfa = tester.widget<QuranPage>(find.byType(QuranPage));
        expect(sayfa.surum, QuranSurum.arapca);
        expect(sayfa.pdfAsset, 'assets/Kuran_Arapca.pdf');
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 600));
      },
    );

    testWidgets(
      'Tek Kur\'an girişi Türkçe iken Türkçe PDF ile QuranPage açar',
      (tester) async {
        LanguageManager.init('tr');
        await _drawerAc(tester, drawer: _drawerOlustur());

        final kuran = find.descendant(
          of: find.byType(ListView),
          matching: find.text(ceviri('kuran')),
        );
        await _drawerKaydirVeBul(tester, kuran);
        expect(kuran, findsOneWidget);

        await tester.tap(kuran);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final sayfa = tester.widget<QuranPage>(find.byType(QuranPage));
        expect(sayfa.surum, QuranSurum.turkce);
        expect(sayfa.pdfAsset, 'assets/turkcequran.pdf');
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 600));
      },
    );

    testWidgets(
      '360x640 dar ekranda ve 1.3x yazı ölçeğinde tr, en, ar, de, ru, id dillerinde AppDrawer sıfır taşma ile çalışır',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        for (final dil in const ['tr', 'en', 'ar', 'de', 'ru', 'id']) {
          LanguageManager.init(dil);

          await _drawerAc(
            tester,
            drawer: _drawerOlustur(),
            yaziOlcegi: 1.3,
          );
          expect(
            tester.takeException(),
            isNull,
            reason:
                '$dil dilinde AppDrawer 360x640 (1.3x) açılışta taşma olmamalı',
          );

          final anaScrollable = _drawerScrollable();
          for (var i = 0; i < 3; i++) {
            await tester.drag(anaScrollable, const Offset(0, -400));
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason:
                  '$dil dilinde AppDrawer 360x640 (1.3x) kaydırmada taşma olmamalı',
            );
          }
        }
      },
    );
  });

  group('AppDrawerHost kalıcı drawer davranışı', () {
    Widget hostOlustur({Key? hostKey}) {
      return MaterialApp(
        theme: AppTheme.dark,
        home: AppDrawerHost(
          key: hostKey,
          drawer: _drawerOlustur(),
          child: const Center(child: Text('GOVDE')),
        ),
      );
    }

    testWidgets(
      'Drawer kapalıyken ağaçta kalır ama Offstage olduğu için çizilmez ve hit-test almaz',
      (tester) async {
        final hostKey = GlobalKey<AppDrawerHostState>();
        await tester.pumpWidget(hostOlustur(hostKey: hostKey));
        await tester.pumpAndSettle();

        expect(find.byType(AppDrawer), findsNothing);
        expect(
          find.byType(AppDrawer, skipOffstage: false),
          findsOneWidget,
        );
        expect(find.text('GOVDE'), findsOneWidget);

        expect(find.byType(IgnorePointer), findsWidgets);
        final govde = find.text('GOVDE');
        final konum = tester.getCenter(govde);
        await tester.tapAt(konum);
        await tester.pumpAndSettle();
        expect(find.byType(AppDrawer), findsNothing);

        hostKey.currentState!.openDrawer();
        await tester.pumpAndSettle();
        expect(find.byType(AppDrawer), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Android geri tuşu açık drawer\'ı kapatır (PopScope)',
      (tester) async {
        final hostKey = GlobalKey<AppDrawerHostState>();
        await tester.pumpWidget(hostOlustur(hostKey: hostKey));
        await tester.pumpAndSettle();

        hostKey.currentState!.openDrawer();
        await tester.pumpAndSettle();
        expect(find.byType(AppDrawer), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(AppDrawer), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
