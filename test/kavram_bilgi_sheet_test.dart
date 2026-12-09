import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/qibla_page.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/common/kavram_bilgi_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    await StorageService.init();
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  tearDown(() {
    StorageService.debugReset();
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  group('KavramBilgi birim testleri', () {
    test('3 kavram 18 dilin tamamında eksiksiz içerik üretir', () {
      expect(
        KavramBilgi.konuKimlikleri,
        equals({'kerahat', 'ebced', 'kible'}),
      );

      for (final konuId in KavramBilgi.konuKimlikleri) {
        for (final dil in dunyaDilleriMap.keys) {
          final veri = KavramBilgi.icerik(konuId, dil);
          expect(veri, isNotNull, reason: '$konuId / $dil boş olmamalı');
          expect(veri!.baslik.trim(), isNotEmpty);
          expect(veri.kategori.trim(), isNotEmpty);
          expect(veri.ozet.trim(), isNotEmpty);
          expect(veri.maddeler, isNotEmpty);
          for (final madde in veri.maddeler) {
            expect(madde.trim(), isNotEmpty);
          }
        }
      }

      expect(KavramBilgi.icerik('olmayan_konu', 'tr'), isNull);
    });
  });

  group('KavramBilgi alt pencere ve (?) bilgi butonları widget testleri', () {
    testWidgets(
      'QiblaPage (?) butonu ve ebced alt penceresi 360x640 taşmadan açılır',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            theme: AppTheme.dark,
            home: QiblaPage(
              sensorleriBaslat: false,
              konumSaglayici: () async => (
                lat: 41.0082,
                lon: 28.9784,
                sehirYedegi: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('kible_bilgi_buton')));
        await tester.pumpAndSettle();
        expect(
          find.text(KavramBilgi.icerik('kible', 'tr')!.baslik),
          findsOneWidget,
        );
        expect(find.byKey(const Key('rehber_tumunu_ac_buton')), findsNothing);
        expect(tester.takeException(), isNull);

        LanguageManager.init('ar');
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            theme: AppTheme.dark,
            home: Scaffold(
              body: Builder(
                builder: (ctx) => Center(
                  child: TextButton(
                    key: const Key('test_ebced_ac'),
                    onPressed: () => KavramBilgi.goster(ctx, 'ebced'),
                    child: const Text('Ac'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('test_ebced_ac')));
        await tester.pumpAndSettle();
        expect(
          find.text(KavramBilgi.icerik('ebced', 'ar')!.baslik),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}
