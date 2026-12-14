import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/guncelleme_diyalogu.dart';
import 'package:zikirmatik/guncelleme_metinleri.dart';
import 'package:zikirmatik/guncelleme_servisi.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/theme/app_theme.dart';
import 'package:zikirmatik/widgets/app_drawer.dart';

class _SahteIndirme implements IndirmeGorevi {
  void Function(double ilerleme)? ilerleme;
  final Completer<void> _bitis = Completer<void>();
  bool iptalEdildi = false;

  @override
  Future<void> basla({required void Function(double ilerleme) ilerleme}) {
    this.ilerleme = ilerleme;
    return _bitis.future;
  }

  void tamamla() {
    if (!_bitis.isCompleted) _bitis.complete();
  }

  @override
  Future<void> iptalEt() async {
    iptalEdildi = true;
    if (!_bitis.isCompleted) _bitis.complete();
  }
}

Widget _drawerOlustur() {
  return AppDrawer(
    seciliSehir: 'İstanbul',
    hicriTarih: '15 Ramazan 1447',
    onSehirSec: () {},
    onAyarlar: () {},
  );
}

Future<void> _drawerAc(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(drawer: _drawerOlustur(), body: const SizedBox.shrink()),
    ),
  );
  await tester.pumpAndSettle();

  tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
  await tester.pumpAndSettle();
}

Future<void> _diyalogAc(
  WidgetTester tester, {
  required GuncellemeDiyalogu diyalog,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () {
              showDialog<void>(
                context: context,
                barrierDismissible: false,
                builder: (_) => diyalog,
              );
            },
            child: const Text('AÇ'),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('AÇ'));
  await tester.pump();
}

Future<void> _indirmeBaslayanaKadarPump(
  WidgetTester tester,
  _SahteIndirme sahte,
) async {
  for (var i = 0; i < 10 && sahte.ilerleme == null; i++) {
    await tester.pump();
  }
  expect(sahte.ilerleme, isNotNull, reason: 'İndirme başlamadı');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    await StorageService.init();
    GuncellemeServisi.debugReset();
    LanguageManager.init('tr');
  });

  tearDown(() {
    LanguageManager.init('tr');
    GuncellemeServisi.debugReset();
  });

  group('Drawer güncelleme satırı', () {
    testWidgets('Yeni sürüm yoksa güncelleme satırı hiç gösterilmez', (
      tester,
    ) async {
      await _drawerAc(tester);

      expect(find.byKey(const Key('drawer_guncelleme_satiri')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Bilinen sürüm mevcut sürümden eskiyse satır gösterilmez', (
      tester,
    ) async {
      GuncellemeServisi.guncellemeNotifier.value = const GuncellemeBilgisi(
        surum: '1.3.44',
        apkUrl: 'https://example.com/Zikirmatik.apk',
      );

      await _drawerAc(tester);

      expect(find.byKey(const Key('drawer_guncelleme_satiri')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Yeni sürüm varsa altın vurgulu satır 18 dilde görünür', (
      tester,
    ) async {
      GuncellemeServisi.guncellemeNotifier.value = const GuncellemeBilgisi(
        surum: '9.9.9',
        apkUrl: 'https://example.com/Zikirmatik.apk',
      );

      for (final dil in dunyaDilleriMap.keys) {
        LanguageManager.init(dil);
        await _drawerAc(tester);

        final satir = find.byKey(const Key('drawer_guncelleme_satiri'));
        expect(satir, findsOneWidget, reason: '$dil güncelleme satırı yok');

        final beklenen =
            '${GuncellemeMetinleri.ceviri(dil, 'guncelle')} • v9.9.9';
        final etiket = find.text(beklenen);
        expect(etiket, findsOneWidget, reason: '$dil metni yanlış');

        final metin = tester.widget<Text>(etiket);
        expect(
          metin.textDirection,
          {'ar', 'fa', 'ur'}.contains(dil)
              ? TextDirection.rtl
              : TextDirection.ltr,
        );
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      }
    });
  });

  group('Güncelleme indirme diyaloğu', () {
    testWidgets('İlerleme yüzdesi gösterir, bitince kurucuya devreder', (
      tester,
    ) async {
      final sahte = _SahteIndirme();
      File? kurulan;

      await _diyalogAc(
        tester,
        diyalog: GuncellemeDiyalogu(
          guncelleme: const GuncellemeBilgisi(
            surum: '1.3.46',
            apkUrl: 'https://example.com/Zikirmatik.apk',
          ),
          geciciKlasor: () async => Directory('C:/sahte_guncelleme'),
          indirmeOlustur: (_) => sahte,
          kurucu: (dosya) async {
            kurulan = dosya;
            return true;
          },
        ),
      );

      await _indirmeBaslayanaKadarPump(tester, sahte);
      expect(find.text('Güncelleme indiriliyor'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('%0'), findsOneWidget);

      sahte.ilerleme!(0.42);
      await tester.pump();
      expect(find.text('%42'), findsOneWidget);

      sahte.tamamla();
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(kurulan, isNotNull);
      expect(kurulan!.path, endsWith('zikirmatik_update.apk'));
      expect(sahte.iptalEdildi, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('İptal indirmeyi durdurur ve diyaloğu kapatır', (tester) async {
      final sahte = _SahteIndirme();

      await _diyalogAc(
        tester,
        diyalog: GuncellemeDiyalogu(
          guncelleme: const GuncellemeBilgisi(
            surum: '1.3.46',
            apkUrl: 'https://example.com/Zikirmatik.apk',
          ),
          geciciKlasor: () async => Directory('C:/sahte_guncelleme'),
          indirmeOlustur: (_) => sahte,
          kurucu: (_) async => true,
        ),
      );

      await _indirmeBaslayanaKadarPump(tester, sahte);
      sahte.ilerleme!(0.3);
      await tester.pump();

      await tester.tap(find.byKey(const Key('guncelleme_iptal_buton')));
      await tester.pumpAndSettle();

      expect(sahte.iptalEdildi, isTrue);
      expect(find.byType(AlertDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Diyalog kapandıktan sonra kurucu hata fırlatırsa host Scaffold SnackBar gösterir',
      (tester) async {
        final sahte = _SahteIndirme();

        await _diyalogAc(
          tester,
          diyalog: GuncellemeDiyalogu(
            guncelleme: const GuncellemeBilgisi(
              surum: '1.3.46',
              apkUrl: 'https://example.com/Zikirmatik.apk',
            ),
            geciciKlasor: () async => Directory('C:/sahte_guncelleme'),
            indirmeOlustur: (_) => sahte,
            kurucu: (_) async => throw Exception('kurulum başarısız'),
          ),
        );

        await _indirmeBaslayanaKadarPump(tester, sahte);
        sahte.tamamla();
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsNothing);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text(ceviri('hata')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('18 dilde başlık ve iptal metni boş değildir', (tester) async {
      for (final dil in dunyaDilleriMap.keys) {
        expect(
          GuncellemeMetinleri.ceviri(dil, 'guncelleme_indiriliyor').trim(),
          isNotEmpty,
        );
        expect(GuncellemeMetinleri.ceviri(dil, 'iptal').trim(), isNotEmpty);
        expect(GuncellemeMetinleri.ceviri(dil, 'guncelle').trim(), isNotEmpty);
      }
      expect(GuncellemeMetinleri.ceviri('tr', 'iptal'), 'İptal');
    });
  });
}
