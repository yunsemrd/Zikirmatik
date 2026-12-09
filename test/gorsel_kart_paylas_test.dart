import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/esmaul_husna_page.dart';
import 'package:zikirmatik/gorsel_kart_paylas.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
    await StorageService.init();
  });

  tearDown(() {
    LanguageManager.init('tr');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  group('GorselKartPaylas', () {
    testWidgets(
      'kart önizlemesi kategori, başlık, Arapça (RTL), metin, kaynak ve Zikirmatik imzasını gösterir ve kopyalar',
      (tester) async {
        String? kopyalananMetin;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            final args = call.arguments as Map<dynamic, dynamic>?;
            kopyalananMetin = args?['text']?.toString();
          }
          return null;
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      GorselKartPaylas.goster(
                        context: context,
                        kategori: 'Ayet',
                        baslik: 'İnşirah Suresi',
                        arapca: 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا',
                        metin: 'Şüphesiz güçlükle beraber bir kolaylık vardır.',
                        kaynak: 'İnşirah, 5',
                      );
                    },
                    child: const Text('Kartı Aç'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Kartı Aç'));
        await tester.pumpAndSettle();

        expect(find.byType(GorselPaylasimKarti), findsOneWidget);
        expect(
          find.ancestor(
            of: find.byType(GorselPaylasimKarti),
            matching: find.byType(RepaintBoundary),
          ),
          findsWidgets,
        );
        expect(find.text('Ayet'), findsOneWidget);
        expect(find.text('İnşirah Suresi'), findsOneWidget);
        expect(find.text('فَإِنَّ مَعَ الْعُسْرِ يُسْرًا'), findsOneWidget);
        expect(
          find.text('Şüphesiz güçlükle beraber bir kolaylık vardır.'),
          findsOneWidget,
        );
        expect(find.text('İnşirah, 5'), findsOneWidget);
        expect(find.text('Zikirmatik'), findsOneWidget);

        final arapcaWidget = tester.widget<Text>(
          find.text('فَإِنَّ مَعَ الْعُسْرِ يُسْرًا'),
        );
        expect(arapcaWidget.textDirection, TextDirection.rtl);

        expect(
          find.byKey(const Key('gorsel_kart_png_paylas_buton')),
          findsOneWidget,
        );
        expect(find.text('Görsel Olarak Paylaş (PNG)'), findsOneWidget);

        final kopyalaButon = find.byKey(const Key('gorsel_kart_kopyala_buton'));
        expect(kopyalaButon, findsOneWidget);
        expect(find.text('Metin Olarak Kopyala'), findsOneWidget);

        await tester.tap(kopyalaButon);
        await tester.pump();

        expect(kopyalananMetin, isNotNull);
        expect(kopyalananMetin, contains('İnşirah Suresi'));
        expect(kopyalananMetin, contains('فَإِنَّ مَعَ الْعُسْرِ يُسْرًا'));
        expect(
          kopyalananMetin,
          contains('Şüphesiz güçlükle beraber bir kolaylık vardır.'),
        );
        expect(kopyalananMetin, contains('İnşirah, 5'));
        expect(kopyalananMetin, contains('Zikirmatik'));
      },
    );

    testWidgets(
      'EsmaulHusnaPage detay görünümündeki esma_gorsel_kart_buton görsel kartı açar',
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

        final buton = find.byKey(const Key('esma_gorsel_kart_buton'));
        expect(buton, findsOneWidget);

        await tester.tap(buton);
        await tester.pumpAndSettle();

        final kart = find.byType(GorselPaylasimKarti);
        expect(kart, findsOneWidget);
        expect(
          find.descendant(of: kart, matching: find.text('Er-Rahmân')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: kart, matching: find.text('الرَّحْمَنُ')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: kart,
            matching: find.text(esmaulHusnaListesi[1].turkceAnlam),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: kart, matching: find.text('Zikirmatik')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '360x640 dar ekranda GorselKartPaylas taşma olmadan çizilir',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      GorselKartPaylas.goster(
                        context: context,
                        kategori: 'Esmaül Hüsna',
                        baslik: "Zü'l-Celâli ve'l-İkrâm",
                        arapca: 'ذُو الْجَلَالِ وَالْإِكْرَامِ',
                        metin:
                            'Hem büyüklük ve azamet, hem de sınırsız ikram sahibi.',
                        kaynak: '85 / 99 • Ebced: 1100',
                      );
                    },
                    child: const Text('Önizle'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Önizle'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(GorselPaylasimKarti), findsOneWidget);
        expect(
          find.byKey(const Key('gorsel_kart_png_paylas_buton')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('gorsel_kart_kopyala_buton')),
          findsOneWidget,
        );
      },
    );
  });
}
