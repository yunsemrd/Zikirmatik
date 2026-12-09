import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/ramazan_page.dart';
import 'package:zikirmatik/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    await StorageService.init();
    LanguageManager.init('tr');
  });

  testWidgets('RamazanPage 360x640 ve 1.3x ölçekte taşmaz',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: RamazanPage(
            vakitler: {'Fajr': '05:10', 'Maghrib': '19:45'},
            sehir: 'İstanbul',
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'RamazanPage dil değişimine reaktif güncellenir ve saat dilimi eklerini temizler',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RamazanPage(
          vakitler: {'Fajr': '05:42 (CET)', 'Maghrib': '18:15 (CET)'},
          sehir: 'Berlin',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Ramazan'), findsOneWidget);
    expect(find.text('Sahur'), findsOneWidget);
    expect(find.text('İftar'), findsOneWidget);
    expect(find.text('Sahur alarmı'), findsOneWidget);
    expect(find.text('05:42'), findsOneWidget);
    expect(find.text('18:15'), findsOneWidget);
    expect(find.text('05:42 (CET)'), findsNothing);
    expect(find.text('18:15 (CET)'), findsNothing);

    await LanguageManager.setLanguage('en');
    await tester.pump();

    expect(find.text('Ramadan'), findsOneWidget);
    expect(find.text('Suhoor'), findsOneWidget);
    expect(find.text('Iftar'), findsOneWidget);
    expect(find.text('Suhoor alarm'), findsOneWidget);
    expect(find.text('Ramazan'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
