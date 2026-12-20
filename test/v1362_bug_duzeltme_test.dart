import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/home_screen.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/app_dialogs.dart';
import 'package:zikirmatik/widgets/app_drawer_host.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    await StorageService.init();
    LanguageManager.init('tr');
  });

  testWidgets(
    'AppDrawerHost endDrawer acilip kapanir ve status listener tetiklenir',
    (tester) async {
      final hostKey = GlobalKey<AppDrawerHostState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: AppDrawerHost(
              key: hostKey,
              drawer: const SizedBox(width: 200, child: Text('SOL')),
              endDrawer: const SizedBox(width: 200, child: Text('SAG')),
              child: const Center(child: Text('GOVDE')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SAG'), findsNothing);
      hostKey.currentState!.openEndDrawer();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('SAG'), findsOneWidget);

      final fade = tester.widget<FadeTransition>(
        find.descendant(
          of: find.byType(AppDrawerHost),
          matching: find.byType(FadeTransition, skipOffstage: false),
          skipOffstage: false,
        ),
      );
      final durumlar = <AnimationStatus>[];
      void dinle(AnimationStatus durum) => durumlar.add(durum);
      fade.opacity.addStatusListener(dinle);

      hostKey.currentState!.closeEndDrawer();
      await tester.pumpAndSettle();
      fade.opacity.removeStatusListener(dinle);

      expect(durumlar, contains(AnimationStatus.dismissed));
      expect(find.text('SAG'), findsNothing);
    },
  );

  testWidgets(
    'sehirSeciciAc setSheetState sonrasi cift secimde tek kez cagri yapar',
    (tester) async {
      final secilenler = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => AppDialogs.sehirSeciciAc(
                  context: context,
                  seciliSehir: 'İSTANBUL',
                  onSehirSecildi: secilenler.add,
                ),
                child: const Text('AC'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('AC'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'ANKARA');
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      final satir = find.text('ANKARA').last;
      await tester.tap(satir, warnIfMissed: false);
      await tester.tap(satir, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(secilenler, ['ANKARA']);
    },
  );

  testWidgets(
    'Ana ekranda sifirlama cift tetiklenmede tek onay diyalogu acar',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'secili sehir': 'İSTANBUL',
        'Zikir Sayisi': 5,
        'zikir_sayaclari': '{"subhanallah":5}',
      });
      StorageService.debugReset();
      await StorageService.init();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const MyHomePage(title: 'Zikirmatik'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final sifirlaBtn = find.text(ceviri('sifirla'));
      await tester.ensureVisible(sifirlaBtn);
      await tester.pump();
      await tester.tap(sifirlaBtn);
      await tester.tap(sifirlaBtn, warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.text(ceviri('kapat')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(AlertDialog), findsNothing);
    },
  );
}
