import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/app_drawer_host.dart';
import 'package:zikirmatik/widgets/common/app_background.dart';
import 'package:zikirmatik/widgets/home/dhikr_ring.dart';

void main() {
  testWidgets(
    'AppDrawerHost SlideTransition ve FadeTransition kullanir ve kapaliyken Offstage kalir',
    (tester) async {
      final hostKey = GlobalKey<AppDrawerHostState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: AppDrawerHost(
              key: hostKey,
              drawer: const SizedBox(
                width: 240,
                child: Text('CEKMECE'),
              ),
              child: const Center(child: Text('GOVDE')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AppDrawerHost),
          matching: find.byType(SlideTransition, skipOffstage: false),
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AppDrawerHost),
          matching: find.byType(FadeTransition, skipOffstage: false),
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      expect(find.text('CEKMECE'), findsNothing);
      expect(find.text('CEKMECE', skipOffstage: false), findsOneWidget);

      hostKey.currentState!.openDrawer();
      await tester.pumpAndSettle();
      expect(find.text('CEKMECE'), findsOneWidget);

      hostKey.currentState!.closeDrawer();
      await tester.pumpAndSettle();
      expect(find.text('CEKMECE'), findsNothing);
    },
  );

  testWidgets(
    'DhikrRing counterListenable degistiginde ust widget yeniden kurulmadan guncellenir',
    (tester) async {
      final sayac = ValueNotifier<int>(5);
      addTearDown(sayac.dispose);
      var ustBuildSayisi = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                ustBuildSayisi++;
                return DhikrRing(
                  zikir: 'subhanallah',
                  counterListenable: sayac,
                  onTap: () {},
                  onReset: () {},
                  onChange: () {},
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();

      expect(ustBuildSayisi, 1);
      expect(find.text('5'), findsOneWidget);

      sayac.value = 6;
      await tester.pump();

      expect(ustBuildSayisi, 1);
      expect(find.text('6'), findsOneWidget);
      expect(find.text('5'), findsNothing);
    },
  );

  testWidgets(
    'AppBackground onbellekle hata firlatmaz ve icerigi cizer',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                AppBackground.onbellekle(context);
                return const AppBackground(
                  child: Center(child: Text('ICERIK')),
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('ICERIK'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
