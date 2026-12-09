import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/app.dart';
import 'package:zikirmatik/home_screen.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/settings_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/home/dhikr_ring.dart';
import 'package:zikirmatik/widgets/home/next_prayer_hero.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    LanguageManager.init('tr');
  });

  Widget sayfa() => MaterialApp(
        theme: ThemeData.dark(),
        home: SettingsPage(
          onDilSec: () {},
          onBildirim: () {},
          onVakitAyarlariDegisti: () {},
          onGorunumDegisti: () {},
        ),
      );

  Future<void> paneliAc(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await StorageService.init();
    await tester.pumpWidget(sayfa());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ana ekranı özelleştir'));
    await tester.pumpAndSettle();
  }

  testWidgets('Özelleştirme paneli bölümleri listeler', (tester) async {
    await paneliAc(tester);

    expect(find.text('Vakit kartı'), findsOneWidget);
    expect(find.text('Vakit şeridi'), findsOneWidget);
    expect(find.text('Kerahat özeti'), findsOneWidget);
    expect(find.text('Günün duası kartı'), findsNothing);
    expect(find.text('Zikir programı'), findsNothing);
    expect(find.text('Hızlı erişim'), findsNothing);
    final kaydirici = find
        .ancestor(
          of: find.text('Vakit kartı'),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Zikir halkası'),
      80,
      scrollable: kaydirici,
    );
    expect(find.text('Zikir halkası'), findsOneWidget);
    expect(find.text('Kapatılamaz'), findsOneWidget);
  });

  testWidgets('Kapatılan bölüm anında kaydedilir', (tester) async {
    await paneliAc(tester);

    final satir = find
        .ancestor(
          of: find.text('Kerahat özeti'),
          matching: find.byType(Row),
        )
        .first;
    final anahtar = find.descendant(of: satir, matching: find.byType(Switch));

    expect(tester.widget<Switch>(anahtar).value, isTrue);
    await tester.tap(anahtar);
    await tester.pumpAndSettle();

    expect(StorageService.gizliBolumler(), contains('kerahat_ozeti'));
    expect(tester.widget<Switch>(anahtar).value, isFalse);
  });

  testWidgets('Tüm 4 bölümün sürükleme tutamacı vardır ve sıfırlama çalışır',
      (tester) async {
    await StorageService.init();
    await StorageService.saveGizliBolumler(['kerahat_ozeti', 'vakit_seridi']);
    await StorageService.saveBolumSirasi([
      'zikir_halkasi',
      'vakit_karti',
      'vakit_seridi',
      'kerahat_ozeti',
    ]);

    await paneliAc(tester);

    expect(find.byIcon(Icons.drag_handle_rounded), findsNWidgets(4));

    final ilkTutamac = find.byIcon(Icons.drag_handle_rounded).first;
    await tester.drag(ilkTutamac, const Offset(0, 140));
    await tester.pumpAndSettle();
    expect(
      StorageService.bolumSirasi().first,
      isNot(StorageService.zikirHalkasiBolumu),
    );

    await tester.tap(find.text('Varsayılana sıfırla'));
    await tester.pumpAndSettle();

    expect(StorageService.gizliBolumler(), isEmpty);
    expect(StorageService.bolumSirasi(), StorageService.varsayilanBolumSirasi);
  });

  testWidgets('Tema rengi ayarlardan seçilip MyApp’e yansır', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await StorageService.init();
    await tester.pumpWidget(sayfa());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Altın'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zümrüt Yeşili').last);
    await tester.pumpAndSettle();

    expect(StorageService.temaRengi(), 'zumrut');
    expect(AppColors.gold, AppColors.temaRenkleri['zumrut']!.vurgu);

    await tester.pumpWidget(const MyApp());
    await tester.pump();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.colorScheme.primary, AppColors.temaRenkleri['zumrut']!.vurgu);
  });

  testWidgets('Ana ekran bölümleri kaydedilen sıraya göre konumlanır',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await StorageService.init();
    await StorageService.saveBolumSirasi([
      'zikir_halkasi',
      'vakit_karti',
      'vakit_seridi',
      'kerahat_ozeti',
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.olustur(),
        home: const MyHomePage(title: 'Zikirmatik'),
      ),
    );
    await tester.pump();

    final halkaTop = tester.getTopLeft(find.byType(DhikrRing)).dy;
    final kartTop = tester.getTopLeft(find.byType(NextPrayerHero)).dy;
    expect(halkaTop, lessThan(kartTop));
  });
}
