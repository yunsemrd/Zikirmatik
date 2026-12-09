import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/cities.dart';
import 'package:zikirmatik/esmaul_husna_page.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/notification_service.dart';
import 'package:zikirmatik/prayer_service.dart';
import 'package:zikirmatik/ramazan_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    StorageService.debugReset();
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    PrayerService.debugResetCaches();
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  tearDown(() {
    StorageService.debugReset();
    PrayerService.debugResetCaches();
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  group('Arka plan bildirim dili ve şehir/vakit korumaları', () {
    test('arkaPlanDiliSec eski in->id, ikincil lokaller ve en yedeğini uygular',
        () {
      expect(
        arkaPlanDiliSec(
          kayitliDil: 'in',
          sistemLocale: const Locale('ja', 'JP'),
        ),
        'id',
      );
      expect(
        arkaPlanDiliSec(
          kayitliDil: null,
          sistemLocale: const Locale('ja', 'JP'),
        ),
        'en',
      );
      expect(
        arkaPlanDiliSec(
          kayitliDil: null,
          sistemLocale: const Locale('in', 'ID'),
        ),
        'id',
      );
      expect(
        arkaPlanDiliSec(
          kayitliDil: null,
          sistemLocale: const Locale('ja', 'JP'),
          sistemLokalleri: const [Locale('ko'), Locale('de', 'DE')],
        ),
        'de',
      );
      expect(
        arkaPlanDiliSec(
          kayitliDil: 'TR',
          sistemLocale: const Locale('en'),
        ),
        'tr',
      );
    });

    test('sehirAdiGoster varsayılan şehirde açık dilKodu parametresini kullanır',
        () {
      LanguageManager.init('tr');
      expect(
        sehirAdiGoster(StorageService.varsayilanSehir, 'en'),
        'Default city',
      );
      expect(
        sehirAdiGoster(StorageService.varsayilanSehir, 'ar'),
        'المدينة الافتراضية',
      );
    });

    test('PrayerService varsayılan şehir veya boş şehir için ağ isteği atmaz',
        () async {
      var istekSayisi = 0;
      PrayerService.httpClient = MockClient((_) async {
        istekSayisi++;
        return http.Response('{}', 200);
      });

      await expectLater(
        PrayerService.fetchPrayerTimes(StorageService.varsayilanSehir),
        throwsException,
      );
      final aylik = await PrayerService.fetchMonthlyPrayerTimes(
        StorageService.varsayilanSehir,
      );
      expect(aylik, isEmpty);
      expect(istekSayisi, 0);
    });
  });

  group('Sayfa yönü, varsayılan şehir ve 360x640 1.3x taşma denetimi', () {
    testWidgets(
      'RamazanPage İmsakiye sekmesi varsayılan şehirle açıldığında ağ hatası yerine şehir seçme uyarısı gösterir',
      (tester) async {
        var istekSayisi = 0;
        PrayerService.httpClient = MockClient((_) async {
          istekSayisi++;
          return http.Response('err', 500);
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: const RamazanPage(
              sehir: StorageService.varsayilanSehir,
              baslangicSekme: 1,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(istekSayisi, 0);
        expect(find.text(ceviri('vakitler_icin_sehir_sec')), findsOneWidget);
        expect(find.text(ceviri('tekrar_dene')), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'EsmaulHusnaPage Arapça dilinde Arapça anlam metnini RTL çizer',
      (tester) async {
        LanguageManager.init('ar');
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            home: const EsmaulHusnaPage(),
          ),
        );
        await tester.pumpAndSettle();

        final anlamAr = esmaulHusnaListesi.first.anlam('ar');
        expect(anlamAr, isNot(equals(esmaulHusnaListesi.first.anlam('en'))));
        final anlamText = tester.widget<Text>(
          find.text(anlamAr).first,
        );
        expect(anlamText.textDirection, TextDirection.rtl);
      },
    );

    testWidgets(
      '360x640 1.3x ölçekte ikincil sayfalar taşma olmadan çizilir',
      (tester) async {
        final hatalar = <FlutterErrorDetails>[];
        final eskiIsleyici = FlutterError.onError;
        FlutterError.onError = (details) {
          hatalar.add(details);
        };

        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;

        try {
          Widget sar(Widget child) => MediaQuery(
                data: const MediaQueryData(
                  size: Size(360, 640),
                  textScaler: TextScaler.linear(1.3),
                ),
                child: MaterialApp(
                  theme: AppTheme.dark,
                  home: child,
                ),
              );

          for (final sayfa in [
            const RamazanPage(
              vakitler: {'Fajr': '05:30', 'Maghrib': '18:20'},
              sehir: 'İSTANBUL',
            ),
            const RamazanPage(
              sehir: StorageService.varsayilanSehir,
              baslangicSekme: 1,
            ),
          ]) {
            await tester.pumpWidget(sar(sayfa));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));
          }

          expect(hatalar, isEmpty);
        } finally {
          FlutterError.onError = eskiIsleyici;
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        }
      },
    );
  });
}
