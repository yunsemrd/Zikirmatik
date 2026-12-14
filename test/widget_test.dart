import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:zikirmatik/app.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/widgets/home/dhikr_ring.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    await StorageService.init();
    LanguageManager.init('tr');
  });

  test('Zikir başına ayrı sayaç kaydedilir ve eski tek sayaçtan devralınır',
      () async {
    SharedPreferences.setMockInitialValues({
      'Zikir Sayisi': 14,
      'zikir tipi': 'subhanallah',
    });
    StorageService.debugReset();
    await StorageService.init();

    expect(StorageService.zikirSayaciFor('subhanallah'), 14);
    expect(StorageService.zikirSayaciFor('elhamdulillah'), 0);

    await StorageService.saveZikirSayaci('elhamdulillah', 27);
    expect(StorageService.zikirSayaciFor('subhanallah'), 14);
    expect(StorageService.zikirSayaciFor('elhamdulillah'), 27);
  });

  testWidgets('Zikir halkası her zikir için bağımsız sayaç tutar',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pump();

    final ring = find.byType(DhikrRing);
    expect(ring, findsOneWidget);

    await tester.ensureVisible(ring);
    await tester.pump();

    await tester.tap(ring);
    await tester.pump();
    await tester.tap(ring);
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.sync_rounded));
    await tester.pump();
    expect(find.text('0'), findsOneWidget);

    await tester.tap(ring);
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byIcon(Icons.sync_rounded));
      await tester.pump();
    }
    expect(find.text('2'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    expect(StorageService.zikirSayaciFor('subhanallah'), 2);
    expect(StorageService.zikirSayaciFor('elhamdulillah'), 1);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'Debounce süresi dolmadan zikir değiştirilince önceki zikrin sayacı ezilmez',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pump();

    final ring = find.byType(DhikrRing);
    await tester.ensureVisible(ring);
    await tester.pump();

    for (var i = 0; i < 3; i++) {
      await tester.tap(ring);
      await tester.pump();
    }
    await tester.tap(find.byIcon(Icons.sync_rounded));
    await tester.pump();
    await tester.tap(ring);
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('Zikir Sayisi'), 1);
    expect(prefs.getString('zikir tipi'), 'elhamdulillah');
    expect(StorageService.zikirSayaciFor('subhanallah'), 3);
    expect(StorageService.zikirSayaciFor('elhamdulillah'), 1);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
