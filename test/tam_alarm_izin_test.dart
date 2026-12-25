import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/notification_service.dart';
import 'package:zikirmatik/storage_service.dart';
import 'package:zikirmatik/widgets/app_dialogs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.debugReset();
    NotificationService.debugResetIzinKancalari();
    await StorageService.init();
    LanguageManager.init('tr');
  });

  tearDown(() {
    NotificationService.debugResetIzinKancalari();
    LanguageManager.init('tr');
  });

  test('tamAlarmIzniIste kancası çalışır ve sıfırlanabilir', () async {
    var cagri = 0;
    NotificationService.debugTamAlarmIzniIste = () async {
      cagri++;
      return true;
    };

    expect(await NotificationService.tamAlarmIzniIste(), isTrue);
    expect(cagri, 1);

    NotificationService.debugResetIzinKancalari();
    expect(NotificationService.debugTamAlarmIzniIste, isNull);
    expect(NotificationService.debugIzinDurumuGetir, isNull);
    expect(NotificationService.debugAyarlariAc, isNull);
  });

  testWidgets(
    'Bildirim sheeti tamAlarmYok iken uyarı gösterir, tıklanınca izin isteyip günceller ve pil ayarlarını korur',
    (tester) async {
      var durum = IzinDurumu.tamAlarmYok;
      var istemeSayisi = 0;

      NotificationService.debugIzinDurumuGetir = () async => durum;
      NotificationService.debugTamAlarmIzniIste = () async {
        istemeSayisi++;
        durum = IzinDurumu.tamam;
        return true;
      };

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => AppDialogs.bildirimSecenekleriGoster(context),
                child: const Text('Ac'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Ac'));
      await tester.pumpAndSettle();

      final sheetScrollable = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      final tamAlarmSatiri = find.byKey(const Key('bildirim_tam_alarm_satiri'));

      await tester.scrollUntilVisible(
        tamAlarmSatiri,
        200,
        scrollable: sheetScrollable,
      );
      await tester.pumpAndSettle();
      expect(tamAlarmSatiri, findsOneWidget);
      expect(find.text(ceviri('tam_alarm_izni')), findsOneWidget);
      expect(find.text(ceviri('tam_alarm_izni_yok')), findsOneWidget);
      expect(find.text(ceviri('pil_ayarlari')), findsOneWidget);

      await tester.tap(tamAlarmSatiri);
      await tester.pumpAndSettle();

      expect(istemeSayisi, 1);
      expect(find.text(ceviri('tam_alarm_izni_acik')), findsOneWidget);
      expect(find.text(ceviri('tam_alarm_izni_yok')), findsNothing);
    },
  );

  testWidgets('Bildirim sheeti tamAlarm izni açıkken açık durum metni gösterir', (
    tester,
  ) async {
    NotificationService.debugIzinDurumuGetir = () async => IzinDurumu.tamam;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => AppDialogs.bildirimSecenekleriGoster(context),
              child: const Text('Ac'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Ac'));
    await tester.pumpAndSettle();

    final sheetScrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    final tamAlarmSatiri = find.byKey(const Key('bildirim_tam_alarm_satiri'));
    await tester.scrollUntilVisible(
      tamAlarmSatiri,
      200,
      scrollable: sheetScrollable,
    );

    expect(find.text(ceviri('tam_alarm_izni_acik')), findsOneWidget);
    expect(find.text(ceviri('tam_alarm_izni_yok')), findsNothing);
  });

  test(
    'AndroidManifest pil muafiyeti ve USE_EXACT_ALARM izni içermez',
    () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      expect(manifest, isNot(contains('REQUEST_IGNORE_BATTERY_OPTIMIZATIONS')));
      expect(manifest, isNot(contains('USE_EXACT_ALARM')));
      expect(manifest, contains('SCHEDULE_EXACT_ALARM'));
    },
  );

  test(
    'AndroidManifest directBootAware ve gereksiz receiver actionlarını içermez',
    () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      expect(manifest, isNot(contains('directBootAware')));
      expect(manifest, isNot(contains('LOCKED_BOOT_COMPLETED')));
      expect(
        manifest,
        isNot(contains('SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED')),
      );
      expect(manifest, contains('android.intent.action.BOOT_COMPLETED'));
      expect(manifest, contains('android.intent.action.MY_PACKAGE_REPLACED'));
      expect(manifest, contains('android.permission.SCHEDULE_EXACT_ALARM'));
    },
  );
}
