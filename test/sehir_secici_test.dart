import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/location_service.dart';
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

  testWidgets(
      'kalıcı konum izni reddinde 360x640 1.3x ölçekte taşmadan ayarlar butonu açılır',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    KonumServisi.debugServisEtkinMi = () async => true;
    KonumServisi.debugIzinDurumu = () async => KonumIzni.kaliciRed;
    addTearDown(KonumServisi.debugReset);

    await StorageService.init();

    bool ayarlarAcildi = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3),
          ),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => AppDialogs.sehirSeciciAc(
                  context: context,
                  seciliSehir: 'DÜZCE',
                  onSehirSecildi: (_) {},
                  ayarlariAc: () async {
                    ayarlarAcildi = true;
                    return true;
                  },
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

    await tester.tap(find.text(ceviri('gps_ile_bul')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sehir_secici_konum_hata')), findsOneWidget);
    expect(find.byKey(const Key('sehir_secici_ayarlar_buton')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('sehir_secici_ayarlar_buton')));
    await tester.pump();

    expect(ayarlarAcildi, isTrue);
    expect(tester.takeException(), isNull);
  });
}
