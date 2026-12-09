import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:zikirmatik/app.dart';
import 'package:zikirmatik/widgets/home/dhikr_ring.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Zikir halkası sayacı artırır', (WidgetTester tester) async {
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

    expect(find.text('1'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('Zikir Sayisi'), 1);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
