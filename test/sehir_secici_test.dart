import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/widgets/app_dialogs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    LanguageManager.init('tr');
  });

  Future<void> seciciyiAc(
    WidgetTester tester, {
    String seciliSehir = 'DÜZCE',
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => AppDialogs.sehirSeciciAc(
                  context: context,
                  seciliSehir: seciliSehir,
                  onSehirSecildi: (_) {},
                ),
                child: const Text('aç'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
  }

  testWidgets('Türkiye şehri seçiliyken Türkiye sekmesi açık başlar',
      (tester) async {
    await StorageService.init();
    await seciciyiAc(tester, seciliSehir: 'DÜZCE');

    expect(find.text('Türkiye'), findsOneWidget);
    expect(find.text('ADANA'), findsOneWidget);
    expect(find.text('BERLİN'), findsNothing);
  });

  testWidgets('Dünya şehri seçiliyken Dünya sekmesi açık başlar',
      (tester) async {
    await StorageService.init();
    await seciciyiAc(tester, seciliSehir: 'BERLİN');

    expect(find.text('Dünya'), findsOneWidget);
    expect(find.text('ALMANYA'), findsOneWidget);
    expect(find.text('ALMANYA (GERMANY)'), findsNothing);
    expect(find.text('BERLİN'), findsAtLeastNWidgets(1));
    expect(find.text('ADANA'), findsNothing);
  });

  testWidgets('Arama tüm ülkelerde sonuç verir', (tester) async {
    await StorageService.init();
    await seciciyiAc(tester);

    await tester.enterText(find.byType(TextField), 'berlin');
    await tester.pumpAndSettle();

    expect(find.text('BERLİN'), findsOneWidget);
    expect(find.text('ALMANYA'), findsOneWidget);
    expect(find.text('ALMANYA (GERMANY)'), findsNothing);
    expect(find.text('ADANA'), findsNothing);
  });

  testWidgets('Dünya şehri ve son kullanılan ülke birlikte açılır',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'sehir_son_ulke': 'ALMANYA (GERMANY)',
    });
    StorageService.debugReset();
    await StorageService.init();

    await seciciyiAc(tester, seciliSehir: 'BERLİN');

    expect(find.text('Dünya'), findsOneWidget);
    expect(find.text('ALMANYA'), findsOneWidget);
    expect(find.text('ALMANYA (GERMANY)'), findsNothing);
    expect(find.text('BERLİN'), findsAtLeastNWidgets(1));
  });

  testWidgets('Varsayılan şehirle açıldığında Dünya sekmesi açık başlar',
      (tester) async {
    await StorageService.init();
    await seciciyiAc(tester, seciliSehir: StorageService.varsayilanSehir);

    expect(find.text('Avrupa'), findsOneWidget);
    expect(find.text('ALMANYA'), findsOneWidget);
    expect(find.text('BERLİN'), findsOneWidget);
    expect(find.text('ADANA'), findsNothing);
  });

  testWidgets('Dünya sekmesi Türkiye sekmesinin solunda yer alır',
      (tester) async {
    await StorageService.init();
    await seciciyiAc(tester);

    final dunyaPos = tester.getTopLeft(find.byKey(const Key('sehir_sekme_dunya')));
    final turkiyePos =
        tester.getTopLeft(find.byKey(const Key('sehir_sekme_turkiye')));

    expect(dunyaPos.dx, lessThan(turkiyePos.dx));
  });
}
