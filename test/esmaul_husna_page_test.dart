import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/esmaul_husna_page.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/common/app_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  tearDown(() {
    LanguageManager.init('tr');
  });

  test('esmaulHusnaListesi 99 ismi eksiksiz ve geçerli alanlarla içerir', () {
    expect(esmaulHusnaListesi.length, 99);

    final okunuslar = <String>{};
    for (var i = 0; i < esmaulHusnaListesi.length; i++) {
      final esma = esmaulHusnaListesi[i];
      expect(esma.sira, i + 1, reason: 'Sıra ${i + 1} hatalı');
      expect(esma.arapca.trim(), isNotEmpty, reason: 'Arapça boş: #${i + 1}');
      expect(esma.okunusu.trim(), isNotEmpty, reason: 'Okunuş boş: #${i + 1}');
      expect(
        esma.turkceAnlam.trim(),
        isNotEmpty,
        reason: 'Türkçe anlam boş: #${i + 1}',
      );
      expect(
        esma.ingilizceAnlam.trim(),
        isNotEmpty,
        reason: 'İngilizce anlam boş: #${i + 1}',
      );
      expect(
        esma.ebced,
        greaterThan(0),
        reason: 'Ebced pozitif olmalı: #${i + 1}',
      );
      expect(
        okunuslar.add(esma.okunusu),
        isTrue,
        reason: 'Tekrarlanan okunuş: ${esma.okunusu}',
      );
    }

    expect(esmaulHusnaListesi.first.okunusu, 'Allâh');
    expect(esmaulHusnaListesi.first.ebced, 66);
    expect(esmaulHusnaListesi.last.sira, 99);
    expect(esmaulHusnaListesi.last.okunusu, 'Es-Sabûr');
    expect(esmaulHusnaListesi.last.ebced, 298);
  });

  testWidgets('EsmaulHusnaPage hatasız çizilir ve liste satırlarını gösterir',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const EsmaulHusnaPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Esmaül Hüsna'), findsOneWidget);
    expect(find.text('99 / 99'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Tümü'), findsOneWidget);
    expect(find.text('Favoriler'), findsOneWidget);
    expect(find.byType(AppCard), findsWidgets);
    expect(find.text('Allâh'), findsOneWidget);
    expect(find.text('Er-Rahmân'), findsOneWidget);
  });

  testWidgets('Arama çubuğu isim ve anlama göre filtreleme yapar',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const EsmaulHusnaPage(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('esma_arama_alani')),
      'Sabur',
    );
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    expect(find.text('1 / 99'), findsOneWidget);
    expect(find.text('Es-Sabûr'), findsOneWidget);
    expect(find.text('Allâh'), findsNothing);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(find.text('99 / 99'), findsOneWidget);
    expect(find.text('Allâh'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('esma_arama_alani')),
      'mahlûkata merhamet',
    );
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    expect(find.text('1 / 99'), findsOneWidget);
    expect(find.text('Er-Rahmân'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('esma_arama_alani')),
      'eslesmeyen_arama_123',
    );
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    expect(find.text('0 / 99'), findsOneWidget);
    expect(find.byIcon(Icons.search_off_rounded), findsOneWidget);
  });

  testWidgets('Liste aşağı kaydırıldığında 99. isme sorunsuz ulaşır',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const EsmaulHusnaPage(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Es-Sabûr'),
      450,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Es-Sabûr'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Favoriler SharedPreferences üzerinden saklanır ve filtrelenir',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      favoriEsmalarKey: ['2'],
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const EsmaulHusnaPage(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.star_border_rounded).first);
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(favoriEsmalarKey), ['1', '2']);

    await tester.tap(find.text('Favoriler'));
    await tester.pumpAndSettle();

    expect(find.text('2 / 99'), findsOneWidget);
    expect(find.text('Allâh'), findsOneWidget);
    expect(find.text('Er-Rahmân'), findsOneWidget);
    expect(find.text('Er-Rahîm'), findsNothing);
  });

  testWidgets('LanguageManager en iken İngilizce başlık ve anlamları gösterir',
      (tester) async {
    LanguageManager.init('en');

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const EsmaulHusnaPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('99 Names of Allah'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
    expect(
      find.text(esmaulHusnaListesi.first.ingilizceAnlam),
      findsOneWidget,
    );
    expect(
      find.text(esmaulHusnaListesi.first.turkceAnlam),
      findsNothing,
    );
  });

  testWidgets('onZikirSecildi verilince detay sheetten zikir seçip sayfayı kapatır',
      (tester) async {
    String? secilen;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => EsmaulHusnaPage(
                        onZikirSecildi: (deger) => secilen = deger,
                      ),
                    ),
                  );
                },
                child: const Text('Ac'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Ac'));
    await tester.pumpAndSettle();
    expect(find.byType(EsmaulHusnaPage), findsOneWidget);

    await tester.tap(find.text('Er-Rahmân'));
    await tester.pumpAndSettle();

    expect(find.text('Geleneksel Zikir Adedi (Ebced)'), findsOneWidget);
    expect(find.text('298'), findsOneWidget);

    await tester.tap(find.text('Zikre Başla'));
    await tester.pumpAndSettle();

    expect(secilen, 'Er-Rahmân');
    expect(find.byType(EsmaulHusnaPage), findsNothing);
  });

  testWidgets('onZikirSecildi yoksa kendi içinde mini Esma sayacı açılır',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const EsmaulHusnaPage(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Er-Rahmân'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Zikre Başla'));
    await tester.pumpAndSettle();

    final sayacButonu = find.byKey(const ValueKey('mini_esma_sayac_buton'));
    expect(sayacButonu, findsOneWidget);
    expect(
      find.descendant(of: sayacButonu, matching: find.text('0')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sayacButonu, matching: find.text('/ 298')),
      findsOneWidget,
    );

    await tester.tap(sayacButonu);
    await tester.pump();
    await tester.tap(sayacButonu);
    await tester.pump();

    expect(
      find.descendant(of: sayacButonu, matching: find.text('2')),
      findsOneWidget,
    );

    await tester.tap(find.text('Sıfırla'));
    await tester.pump();

    expect(
      find.descendant(of: sayacButonu, matching: find.text('0')),
      findsOneWidget,
    );
  });

  testWidgets(
      'onZikirSecildi verilse de mini Esma sayacı açılabilir ve 360x640 1.3x ölçekte taşmaz',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? secilen;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: (context, child) {
          final data = MediaQuery.of(context);
          return MediaQuery(
            data: data.copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          );
        },
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => EsmaulHusnaPage(
                        onZikirSecildi: (deger) => secilen = deger,
                      ),
                    ),
                  );
                },
                child: const Text('Ac'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Ac'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Er-Rahmân'));
    await tester.pumpAndSettle();

    final miniSayacAcButonu =
        find.byKey(const Key('esma_mini_sayac_ac_buton'));
    await tester.scrollUntilVisible(
      miniSayacAcButonu,
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(miniSayacAcButonu, findsOneWidget);

    await tester.tap(miniSayacAcButonu);
    await tester.pumpAndSettle();

    final sayacButonu = find.byKey(const ValueKey('mini_esma_sayac_buton'));
    expect(sayacButonu, findsOneWidget);

    await tester.tap(sayacButonu);
    await tester.pump();

    expect(
      find.descendant(of: sayacButonu, matching: find.text('1')),
      findsOneWidget,
    );
    expect(secilen, isNull);
    expect(find.byType(EsmaulHusnaPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
