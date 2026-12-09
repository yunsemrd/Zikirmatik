import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/cities.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/widgets/app_dialogs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    await StorageService.init();
    LanguageManager.init('tr');
  });

  Future<String?> seciciyiAc(
    WidgetTester tester, {
    String seciliSehir = 'DÜZCE',
    required ValueChanged<String> onSehirSecildi,
  }) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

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
                  onSehirSecildi: onSehirSecildi,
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
    return null;
  }

  testWidgets('Dünya sekmesine tıklayınca ülkeler ve şehirler en üstte açılır',
      (tester) async {
    await seciciyiAc(tester, onSehirSecildi: (_) {});

    expect(find.byKey(const Key('sehir_sekme_turkiye')), findsOneWidget);
    expect(find.byKey(const Key('sehir_sekme_dunya')), findsOneWidget);
    expect(find.text('ADANA'), findsOneWidget);

    await tester.tap(find.byKey(const Key('sehir_sekme_dunya')));
    await tester.pumpAndSettle();

    expect(find.text('ADANA'), findsNothing);
    expect(find.text('Avrupa'), findsOneWidget);
    expect(find.text('ALMANYA'), findsOneWidget);
    expect(find.text('ALMANYA (GERMANY)'), findsNothing);
    expect(find.text('BERLİN'), findsOneWidget);
  });

  testWidgets('Seçili şehir dünya şehriyse varsayılan olarak Dünya sekmesi açılır',
      (tester) async {
    await seciciyiAc(
      tester,
      seciliSehir: 'PARİS',
      onSehirSecildi: (_) {},
    );

    expect(find.text('ADANA'), findsNothing);
    expect(find.text('ALMANYA'), findsOneWidget);
    expect(find.text('ALMANYA (GERMANY)'), findsNothing);
    expect(find.text('BERLİN'), findsOneWidget);
  });

  testWidgets('Ülke satırına tıklayınca o ülkenin ilk şehri seçilir',
      (tester) async {
    String? secilen;
    await seciciyiAc(tester, onSehirSecildi: (s) => secilen = s);

    await tester.tap(find.byKey(const Key('sehir_sekme_dunya')));
    await tester.pumpAndSettle();

    final fransaFinder = find.byKey(const Key('sehir_ulke_FRANSA (FRANCE)'));
    await tester.scrollUntilVisible(
      fransaFinder,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();

    await tester.tap(fransaFinder);
    await tester.pumpAndSettle();

    expect(secilen, 'PARİS');
  });

  testWidgets('Dünya sekmesinden şehir satırına tıklayarak seçim yapılabilir',
      (tester) async {
    String? secilen;
    await seciciyiAc(tester, onSehirSecildi: (s) => secilen = s);

    await tester.tap(find.byKey(const Key('sehir_sekme_dunya')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('BERLİN'));
    await tester.pumpAndSettle();

    expect(secilen, 'BERLİN');
  });

  testWidgets('Ülke adı aramasında şehirler çıkar ve özel şehir önerilmez',
      (tester) async {
    String? secilen;
    await seciciyiAc(tester, onSehirSecildi: (s) => secilen = s);

    await tester.enterText(find.byType(TextField), 'Almanya');
    await tester.pumpAndSettle();

    expect(find.text('BERLİN'), findsOneWidget);
    expect(find.text('FRANKFURT'), findsOneWidget);
    expect(find.textContaining(ceviri('ozel_sehir')), findsNothing);

    await tester.enterText(find.byType(TextField), 'Germany');
    await tester.pumpAndSettle();

    expect(find.text('BERLİN'), findsOneWidget);
    expect(find.text('MÜNİH'), findsOneWidget);
    expect(find.text('MÜNİH (MUNICH)'), findsNothing);
    expect(find.textContaining(ceviri('ozel_sehir')), findsNothing);

    await tester.tap(find.text('FRANKFURT'));
    await tester.pumpAndSettle();

    expect(secilen, 'FRANKFURT');
  });

  testWidgets('Mısır/Egypt ve İngilizce şehir adları doğru çalışır',
      (tester) async {
    await LanguageManager.setLanguage('en');

    expect(sehirAdiGoster('AMSTERDAM', 'en'), 'AMSTERDAM');
    expect(sehirAdiGoster('TOKYO', 'en'), 'TOKYO');
    expect(sehirAdiGoster('NEW YORK', 'en'), 'NEW YORK');
    expect(sehirAdiGoster('KUALA LUMPUR', 'en'), 'KUALA LUMPUR');

    String? secilen;
    await seciciyiAc(tester, onSehirSecildi: (s) => secilen = s);

    await tester.enterText(find.byType(TextField), 'Egypt');
    await tester.pumpAndSettle();

    expect(find.text('CAIRO'), findsOneWidget);
    expect(find.textContaining(ceviri('ozel_sehir')), findsNothing);

    await tester.tap(find.text('CAIRO'));
    await tester.pumpAndSettle();

    expect(secilen, 'KAHİRE (CAIRO)');
  });

  testWidgets(
      'sehirSeciciAc TR ve EN dillerinde parantez göstermez ve eski KAHİRE (CAIRO) kaydıyla uyumludur',
      (tester) async {
    void parantezsizDogrula() {
      for (final textWidget in tester.widgetList<Text>(find.byType(Text))) {
        final metin = textWidget.data ?? '';
        if (RegExp(r'^\(\d+\)$').hasMatch(metin)) continue;
        expect(
          metin.contains('(') || metin.contains(')'),
          isFalse,
          reason: '"$metin" parantez içermemeli',
        );
      }
    }

    await LanguageManager.setLanguage('tr');
    await seciciyiAc(
      tester,
      seciliSehir: 'KAHİRE (CAIRO)',
      onSehirSecildi: (_) {},
    );
    expect(find.text('KAHİRE'), findsAtLeastNWidgets(1));
    expect(find.text('KAHİRE (CAIRO)'), findsNothing);
    expect(find.text('MISIR (EGYPT)'), findsNothing);
    parantezsizDogrula();

    for (final sorgu in const ['Kahire', 'Cairo', 'Mısır', 'Egypt']) {
      await tester.enterText(find.byType(TextField), sorgu);
      await tester.pumpAndSettle();
      expect(find.text('KAHİRE'), findsAtLeastNWidgets(1), reason: sorgu);
      expect(find.text('MISIR'), findsOneWidget, reason: sorgu);
      expect(find.textContaining(ceviri('ozel_sehir')), findsNothing);
      parantezsizDogrula();
    }

    Navigator.of(tester.element(find.byType(TextField))).pop();
    await tester.pumpAndSettle();

    await LanguageManager.setLanguage('en');
    await seciciyiAc(
      tester,
      seciliSehir: 'KAHİRE (CAIRO)',
      onSehirSecildi: (_) {},
    );
    expect(find.text('CAIRO'), findsAtLeastNWidgets(1));
    expect(find.text('KAHİRE (CAIRO)'), findsNothing);
    expect(find.text('MISIR (EGYPT)'), findsNothing);
    parantezsizDogrula();

    for (final sorgu in const ['Kahire', 'Cairo', 'Mısır', 'Egypt']) {
      await tester.enterText(find.byType(TextField), sorgu);
      await tester.pumpAndSettle();
      expect(find.text('CAIRO'), findsAtLeastNWidgets(1), reason: sorgu);
      expect(find.text('EGYPT'), findsOneWidget, reason: sorgu);
      expect(find.textContaining(ceviri('ozel_sehir')), findsNothing);
      parantezsizDogrula();
    }
  });

  testWidgets('Varsayılan şehirle açıldığında Dünya sekmesi açık başlar',
      (tester) async {
    await seciciyiAc(
      tester,
      seciliSehir: StorageService.varsayilanSehir,
      onSehirSecildi: (_) {},
    );

    expect(find.text('Avrupa'), findsOneWidget);
    expect(find.text('ALMANYA'), findsOneWidget);
    expect(find.text('BERLİN'), findsOneWidget);
    expect(find.text('ADANA'), findsNothing);
  });

  testWidgets('Dünya sekmesi Türkiye sekmesinin solunda yer alır',
      (tester) async {
    await seciciyiAc(tester, onSehirSecildi: (_) {});

    final dunyaPos = tester.getTopLeft(find.byKey(const Key('sehir_sekme_dunya')));
    final turkiyePos =
        tester.getTopLeft(find.byKey(const Key('sehir_sekme_turkiye')));

    expect(dunyaPos.dx, lessThan(turkiyePos.dx));
  });
}
