import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/esmaul_husna_page.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/tesbihat_page.dart';
import 'package:zikirmatik/theme/app_theme.dart';

Widget _testApp(
  Widget child, {
  Size? ekranBoyutu,
  double yaziOlcegi = 1.0,
}) {
  return MaterialApp(
    theme: AppTheme.dark,
    home: MediaQuery(
      data: MediaQueryData(
        size: ekranBoyutu ?? const Size(412, 915),
        textScaler: TextScaler.linear(yaziOlcegi),
      ),
      child: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    StorageService.debugReset();
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    LanguageManager.init('tr');
  });

  tearDown(() {
    LanguageManager.init('tr');
  });

  group('Dar ekran (360x640, 1.3x ölçek) taşma denetimi', () {
    testWidgets('EsmaulHusnaPage dar ekranda 1.3x ölçekle taşma yapmaz',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(favoriEsmalarKey, ['1', '2', '3']);

      await tester.pumpWidget(
        _testApp(
          const EsmaulHusnaPage(),
          ekranBoyutu: const Size(360, 640),
          yaziOlcegi: 1.3,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('TesbihatPage dar ekranda 1.3x ölçekle taşma yapmaz',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _testApp(
          const TesbihatPage(),
          ekranBoyutu: const Size(360, 640),
          yaziOlcegi: 1.3,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
