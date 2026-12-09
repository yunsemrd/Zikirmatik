import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/app.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    await StorageService.init();
    LanguageManager.init('tr');
  });

  tearDown(() {
    LanguageManager.init('tr');
  });

  group('LanguageManager.baslangicDiliBelirle', () {
    test('kayıtlı geçerli dil varsa sistem dilinden bağımsız onu seçer', () {
      expect(
        LanguageManager.baslangicDiliBelirle(
          kayitliDil: 'tr',
          sistemLocale: const Locale('en', 'US'),
        ),
        'tr',
      );
      expect(
        LanguageManager.baslangicDiliBelirle(
          kayitliDil: 'ar',
          sistemLocale: const Locale('ja', 'JP'),
        ),
        'ar',
      );
    });

    test('kayıtlı dil desteklenen 18 dilde değilse sistem diline düşer', () {
      expect(
        LanguageManager.baslangicDiliBelirle(
          kayitliDil: 'xx',
          sistemLocale: const Locale('de', 'DE'),
        ),
        'de',
      );
      expect(
        LanguageManager.baslangicDiliBelirle(
          kayitliDil: '',
          sistemLocale: const Locale('fr', 'FR'),
        ),
        'fr',
      );
    });

    test('kayıtlı dil yokken desteklenen 18 sistem dilinin tamamını eşler', () {
      for (final kod in dunyaDilleriMap.keys) {
        expect(
          LanguageManager.baslangicDiliBelirle(
            sistemLocale: Locale(kod, 'XX'),
          ),
          kod,
          reason: '$kod sistem dili doğrudan eşleşmeli',
        );
      }
    });

    test('eski ISO kodu (in -> id) ve büyük/küçük harf normalizasyonu çalışır',
        () {
      expect(
        LanguageManager.baslangicDiliBelirle(
          sistemLocale: const Locale('in', 'ID'),
        ),
        'id',
      );
      expect(
        LanguageManager.baslangicDiliBelirle(
          sistemLocale: const Locale('IN'),
        ),
        'id',
      );
      expect(
        LanguageManager.baslangicDiliBelirle(
          sistemLocale: const Locale('TR', 'TR'),
        ),
        'tr',
      );
    });

    test('yalnızca languageCode ile eşleştirir (ülke ve alfabe alt etiketli)',
        () {
      expect(
        LanguageManager.baslangicDiliBelirle(
          sistemLocale: const Locale.fromSubtags(
            languageCode: 'az',
            scriptCode: 'Latn',
            countryCode: 'AZ',
          ),
        ),
        'az',
      );
      expect(
        LanguageManager.baslangicDiliBelirle(
          sistemLocale: const Locale('fr', 'CA'),
        ),
        'fr',
      );
    });

    test(
        'desteklenmeyen sistem dilinde ve boş lokallerde İngilizce (en) döner',
        () {
      for (final desteklenmeyen in [
        const Locale('ja', 'JP'),
        const Locale('ko', 'KR'),
        const Locale('zh', 'CN'),
        const Locale('pt', 'BR'),
        const Locale('hi', 'IN'),
        const Locale('und'),
      ]) {
        expect(
          LanguageManager.baslangicDiliBelirle(
            sistemLocale: desteklenmeyen,
            sistemLokalleri: [desteklenmeyen],
          ),
          'en',
          reason: '${desteklenmeyen.languageCode} için en dönmeli',
        );
      }

      expect(
        LanguageManager.baslangicDiliBelirle(),
        'en',
      );
    });

    test('birincil locale desteklenmiyorsa sistemLokalleri listesine bakar', () {
      expect(
        LanguageManager.baslangicDiliBelirle(
          sistemLocale: const Locale('ja', 'JP'),
          sistemLokalleri: const [
            Locale('ja', 'JP'),
            Locale('de', 'AT'),
            Locale('tr', 'TR'),
          ],
        ),
        'de',
      );

      expect(
        LanguageManager.baslangicDiliBelirle(
          sistemLocale: const Locale('zh', 'CN'),
          sistemLokalleri: const [
            Locale('zh', 'CN'),
            Locale('ko', 'KR'),
          ],
        ),
        'en',
      );
    });

    test('alt etiketli kayıtlı dil kodlarını (tr_TR, en-US, ar-SA) normalize eder',
        () {
      expect(
        LanguageManager.baslangicDiliBelirle(
          kayitliDil: 'tr_TR',
          sistemLocale: const Locale('en', 'US'),
        ),
        'tr',
      );
      expect(
        LanguageManager.baslangicDiliBelirle(
          kayitliDil: 'en-US',
          sistemLocale: const Locale('tr', 'TR'),
        ),
        'en',
      );
      expect(
        LanguageManager.baslangicDiliBelirle(
          kayitliDil: 'ar-SA',
          sistemLocale: const Locale('de', 'DE'),
        ),
        'ar',
      );
      expect(
        LanguageManager.baslangicDiliBelirle(
          kayitliDil: 'in_ID',
          sistemLocale: const Locale('en', 'US'),
        ),
        'id',
      );
    });
  });

  group('MyApp desteklenenLokaller ve başlangıç durumu', () {
    testWidgets(
      'desteklenmeyen dilde MaterialApp İngilizce locale kullanır ve MyApp dili ezmez',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final secilen = LanguageManager.baslangicDiliBelirle(
          sistemLocale: const Locale('ja', 'JP'),
        );
        LanguageManager.init(secilen);

        await tester.pumpWidget(const MyApp());
        await tester.pump();

        expect(LanguageManager.current, 'en');
        final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(materialApp.locale, const Locale('en'));

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets(
      'kayıtlı dil yokken didChangeLocales ile telefon dili değişince uygulama dili canlı güncellenir',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearLocaleTestValue);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);

        LanguageManager.init('en');

        await tester.pumpWidget(const MyApp());
        await tester.pump();

        tester.platformDispatcher.localeTestValue = const Locale('de', 'DE');
        tester.platformDispatcher.localesTestValue = const [Locale('de', 'DE')];
        await tester.pump();

        expect(LanguageManager.current, 'de');
        var materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(materialApp.locale, const Locale('de'));

        tester.platformDispatcher.localeTestValue = const Locale('ar', 'SA');
        tester.platformDispatcher.localesTestValue = const [Locale('ar', 'SA')];
        await tester.pump();

        expect(LanguageManager.current, 'ar');
        materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(materialApp.locale, const Locale('ar'));

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets(
      'kayıtlı dil yokken AppLifecycleState.resumed güncel platformDispatcher.locale değerine eşitler',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 3200);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearLocaleTestValue);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);

        await tester.pumpWidget(const MyApp());
        await tester.pump();

        tester.platformDispatcher.localeTestValue = const Locale('fr', 'FR');
        tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
        LanguageManager.init('en');

        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pump();

        expect(LanguageManager.current, 'fr');
        final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(materialApp.locale, const Locale('fr'));

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets(
      'manuel dil seçimi varken didChangeLocales ve resumed seçimi korur',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearLocaleTestValue);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);

        await LanguageManager.setLanguage('tr');

        await tester.pumpWidget(const MyApp());
        await tester.pump();

        tester.platformDispatcher.localeTestValue = const Locale('de', 'DE');
        tester.platformDispatcher.localesTestValue = const [Locale('de', 'DE')];
        await tester.pump();

        expect(LanguageManager.current, 'tr');
        var materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(materialApp.locale, const Locale('tr'));

        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pump();

        expect(LanguageManager.current, 'tr');
        materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(materialApp.locale, const Locale('tr'));

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  });
}
