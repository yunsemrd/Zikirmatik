import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/tesbihat_page.dart';
import 'package:zikirmatik/theme/app_theme.dart';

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
    LanguageManager.init('tr');
    AppColors.temaRengiUygula(AppColors.varsayilanTemaRengi);
  });

  void adimBekle(WidgetTester tester, String etiket, int sira, int toplam) {
    expect(find.text(etiket), findsOneWidget);
    final oranFinder = find.text('$sira / $toplam');
    expect(oranFinder, findsOneWidget);
    final directionality = tester.widget<Directionality>(
      find.ancestor(of: oranFinder, matching: find.byType(Directionality)).first,
    );
    expect(directionality.textDirection, TextDirection.ltr);
  }

  Future<void> sayfayiAc(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const TesbihatPage(),
      ),
    );
    await tester.pump();
  }

  test('7 tesbihat adımı ve hedefleri doğru tanımlı olmalı', () {
    expect(tesbihatAdimlari.length, 7);
    expect(
      tesbihatAdimlari.map((adim) => adim.hedef).toList(),
      const [1, 33, 33, 33, 1, 1, 10],
    );
    for (final adim in tesbihatAdimlari) {
      expect(adim.arapca.trim(), isNotEmpty);
      expect(adim.okunusuTr.trim(), isNotEmpty);
      expect(adim.okunusuEn.trim(), isNotEmpty);
      expect(adim.mealiTr.trim(), isNotEmpty);
      expect(adim.mealiEn.trim(), isNotEmpty);
    }
  });

  testWidgets('Adım 1 Âyetü’l-Kürsî açılır, dokununca titreşim ve geçiş olur',
      (tester) async {
    final platformCagrilari = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      platformCagrilari.add(call);
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await sayfayiAc(tester);

    expect(find.text('Tesbihat'), findsOneWidget);
    adimBekle(tester, 'Adım', 1, 7);
    expect(find.text("Âyetü'l-Kürsî"), findsOneWidget);
    expect(find.text('0 / 1'), findsOneWidget);
    expect(find.text('0 / 112'), findsOneWidget);
    expect(find.text('Okunuşu'), findsOneWidget);
    expect(find.text('Meali'), findsOneWidget);

    final dokunButonu = find.byKey(const ValueKey('tesbihat_dokun_butonu'));
    expect(dokunButonu, findsOneWidget);

    await tester.tap(dokunButonu);
    await tester.pump();

    expect(
      platformCagrilari.where(
        (c) =>
            c.method == 'HapticFeedback.vibrate' &&
            c.arguments == 'HapticFeedbackType.selectionClick',
      ),
      hasLength(1),
    );
    adimBekle(tester, 'Adım', 2, 7);
    expect(find.text('Sübhânallah'), findsOneWidget);
    expect(find.text('0 / 33'), findsOneWidget);
    expect(find.text('1 / 112'), findsOneWidget);

    for (var i = 0; i < 5; i++) {
      await tester.tap(dokunButonu);
      await tester.pump();
    }
    expect(find.text('5 / 33'), findsOneWidget);
    expect(find.text('Kalan: 28'), findsOneWidget);
    expect(find.text('6 / 112'), findsOneWidget);

    for (var i = 0; i < 28; i++) {
      await tester.tap(dokunButonu);
      await tester.pump();
    }
    adimBekle(tester, 'Adım', 3, 7);
    expect(find.text('Elhamdülillah'), findsOneWidget);
    expect(find.text('0 / 33'), findsOneWidget);
    expect(find.text('34 / 112'), findsOneWidget);
  });

  testWidgets('Tüm 7 adım tamamlanınca kutlama ekranı açılır ve baştan başlar',
      (tester) async {
    await sayfayiAc(tester);

    final dokunButonu = find.byKey(const ValueKey('tesbihat_dokun_butonu'));

    expect(find.text("Âyetü'l-Kürsî"), findsOneWidget);
    await tester.tap(dokunButonu);
    await tester.pump();

    expect(find.text('Sübhânallah'), findsOneWidget);
    for (var i = 0; i < 33; i++) {
      await tester.tap(dokunButonu);
      await tester.pump();
    }

    expect(find.text('Elhamdülillah'), findsOneWidget);
    for (var i = 0; i < 33; i++) {
      await tester.tap(dokunButonu);
      await tester.pump();
    }

    adimBekle(tester, 'Adım', 4, 7);
    expect(find.text('Allâhu Ekber'), findsAtLeastNWidgets(1));
    for (var i = 0; i < 33; i++) {
      await tester.tap(dokunButonu);
      await tester.pump();
    }

    adimBekle(tester, 'Adım', 5, 7);
    expect(find.text('Lâ ilâhe illallâhu vahdehû'), findsOneWidget);
    await tester.tap(dokunButonu);
    await tester.pump();

    adimBekle(tester, 'Adım', 6, 7);
    expect(
      find.textContaining('اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ'),
      findsOneWidget,
    );
    await tester.tap(dokunButonu);
    await tester.pump();

    adimBekle(tester, 'Adım', 7, 7);
    expect(find.text('Salavat-ı Şerife'), findsOneWidget);
    for (var i = 0; i < 10; i++) {
      await tester.tap(dokunButonu);
      await tester.pump();
    }

    expect(find.text('Tesbihat Tamamlandı'), findsOneWidget);
    expect(find.text('7 / 7'), findsOneWidget);
    expect(find.text('112'), findsOneWidget);

    final bastanBasla =
        find.byKey(const ValueKey('tesbihat_bastan_basla_butonu'));
    await tester.ensureVisible(bastanBasla);
    await tester.pump();
    await tester.tap(bastanBasla);
    await tester.pump();

    adimBekle(tester, 'Adım', 1, 7);
    expect(find.text("Âyetü'l-Kürsî"), findsOneWidget);
    expect(find.text('0 / 1'), findsOneWidget);
    expect(find.text('0 / 112'), findsOneWidget);
  });

  testWidgets('Önceki/Sonraki butonları ve adım çipleri sayaçları korur',
      (tester) async {
    await sayfayiAc(tester);

    final sonraki = find.byKey(const ValueKey('tesbihat_sonraki_butonu'));
    final onceki = find.byKey(const ValueKey('tesbihat_onceki_butonu'));
    final dokun = find.byKey(const ValueKey('tesbihat_dokun_butonu'));

    await tester.tap(sonraki);
    await tester.pump();
    adimBekle(tester, 'Adım', 2, 7);

    for (var i = 0; i < 3; i++) {
      await tester.tap(dokun);
      await tester.pump();
    }
    expect(find.text('3 / 33'), findsOneWidget);

    await tester.tap(sonraki);
    await tester.pump();
    adimBekle(tester, 'Adım', 3, 7);

    await tester.tap(onceki);
    await tester.pump();
    adimBekle(tester, 'Adım', 2, 7);
    expect(find.text('3 / 33'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tesbihat_adim_cipi_7')));
    await tester.pump();
    adimBekle(tester, 'Adım', 7, 7);
    expect(find.text('Salavat-ı Şerife'), findsOneWidget);

    await tester.tap(sonraki);
    await tester.pump();
    expect(find.text('Tesbihat Tamamlandı'), findsOneWidget);
    expect(find.text('0 / 7'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('İngilizce dilinde ve dar ekranda taşma olmadan çalışır',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    LanguageManager.init('en');
    await sayfayiAc(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Tasbihat'), findsOneWidget);
    adimBekle(tester, 'Step', 1, 7);
    expect(find.text('Ayat al-Kursi'), findsOneWidget);
    expect(find.text('Pronunciation'), findsOneWidget);
    expect(find.text('Meaning'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tesbihat_dokun_butonu')));
    await tester.pump();
    expect(tester.takeException(), isNull);
    adimBekle(tester, 'Step', 2, 7);
    expect(find.text('Subhanallah'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tesbihat_adim_cipi_7')));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Salawat'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tesbihat_sonraki_butonu')));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Tasbihat Completed'), findsOneWidget);
    expect(find.text('Restart'), findsOneWidget);
  });

  testWidgets(
      'Fiziksel tuşlarla sayaç ilerler ve Adımı Sıfırla önceki adımları korur',
      (tester) async {
    await sayfayiAc(tester);

    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('tesbihat_dokun_butonu')),
        matching: find.byType(RepaintBoundary),
      ),
      findsWidgets,
    );

    final adimSifirlaFinder =
        find.byKey(const Key('tesbihat_adim_sifirla_buton'));
    expect(adimSifirlaFinder, findsOneWidget);
    expect(find.text('Adımı Sıfırla'), findsOneWidget);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.audioVolumeUp);
    await tester.pump();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.audioVolumeUp);
    await tester.pump();

    adimBekle(tester, 'Adım', 2, 7);
    expect(find.text('Sübhânallah'), findsOneWidget);
    expect(find.text('0 / 33'), findsOneWidget);
    expect(find.text('1 / 112'), findsOneWidget);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(find.text('1 / 33'), findsOneWidget);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(find.text('1 / 33'), findsOneWidget);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.numpadAdd);
    await tester.pump();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.numpadAdd);
    await tester.pump();

    expect(find.text('3 / 33'), findsOneWidget);
    expect(find.text('4 / 112'), findsOneWidget);

    await tester.tap(adimSifirlaFinder);
    await tester.pump();

    adimBekle(tester, 'Adım', 2, 7);
    expect(find.text('0 / 33'), findsOneWidget);
    expect(find.text('Kalan: 33'), findsOneWidget);
    expect(find.text('1 / 112'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tesbihat_onceki_butonu')));
    await tester.pump();
    adimBekle(tester, 'Adım', 1, 7);
    expect(find.text('1 / 1'), findsOneWidget);
  });

  testWidgets('Adımı Sıfırla tr/en/ar etiketleri ve 360x640 taşma kontrolü',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final beklenenler = {
      'tr': 'Adımı Sıfırla',
      'en': 'Reset Step',
      'ar': 'تصفير الخطوة',
    };
    for (final giris in beklenenler.entries) {
      LanguageManager.init(giris.key);
      await sayfayiAc(tester);
      expect(tester.takeException(), isNull);
      expect(find.text(giris.value), findsOneWidget);
    }
  });

  testWidgets(
      'Tesbihat ilerlemesi kısa süreliğine saklanır, kapatılıp açılınca devam eder ve baştan başlatınca silinir',
      (tester) async {
    await sayfayiAc(tester);
    final dokun = find.byKey(const ValueKey('tesbihat_dokun_butonu'));

    for (var i = 0; i < 6; i++) {
      await tester.tap(dokun);
      await tester.pump();
    }
    adimBekle(tester, 'Adım', 2, 7);
    expect(find.text('5 / 33'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await sayfayiAc(tester);

    adimBekle(tester, 'Adım', 2, 7);
    expect(find.text('5 / 33'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tesbihat_sifirla_butonu')));
    await tester.pump();
    adimBekle(tester, 'Adım', 1, 7);
    expect(StorageService.tesbihatDurumuSync(), isNull);
  });

  test('30 dakikayı aşan Tesbihat durumu sıfırlanır', () async {
    final eskiZaman = DateTime.now().subtract(const Duration(minutes: 31));
    await StorageService.saveTesbihatDurumu(
      adimIndex: 2,
      sayaclar: const [1, 33, 4, 0, 0, 0, 0],
      simdi: eskiZaman,
    );

    expect(StorageService.tesbihatDurumuSync(), isNull);
  });
}
