import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/cities.dart';
import 'package:zikirmatik/home_screen.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/widgets/home/next_prayer_hero.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    LanguageManager.init('tr');
  });

  test('Şehir seçilmediyse varsayılan işaret değeri kaydedilir', () async {
    await StorageService.init();

    expect(StorageService.loadAllSync()['city'], StorageService.varsayilanSehir);
    expect(
      StorageService.loadAllSync()['city'],
      isNot('DÜZCE'),
    );
  });

  test('Varsayılan şehir işaret değeri dillere göre gösterilir', () {
    LanguageManager.init('tr');
    expect(
      sehirAdiGoster(StorageService.varsayilanSehir),
      'Varsayılan şehir',
    );

    LanguageManager.init('en');
    expect(
      sehirAdiGoster(StorageService.varsayilanSehir),
      'Default city',
    );

    LanguageManager.init('ar');
    expect(
      sehirAdiGoster(StorageService.varsayilanSehir),
      'المدينة الافتراضية',
    );
  });

  testWidgets(
    'Şehir yokken ana ekran vakit hesaplamaz, uyarı gösterir ve 6 saniye sonra kapanır',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await StorageService.init();

      await tester.pumpWidget(
        const MaterialApp(home: MyHomePage(title: 'Zikirmatik')),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      final hero = tester.widget<NextPrayerHero>(find.byType(NextPrayerHero));
      expect(hero.sehirBekleniyor, isTrue);
      expect(hero.vakitler, isEmpty);
      expect(find.text('Vakitler için şehir seçin'), findsOneWidget);

      expect(find.text('Vakitler için bir şehir seçin.'), findsOneWidget);

      await tester.pump(const Duration(seconds: 6));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Vakitler için bir şehir seçin.'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
