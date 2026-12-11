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
