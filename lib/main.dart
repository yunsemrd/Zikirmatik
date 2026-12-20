import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'app.dart';
import 'languages.dart';
import 'notification_service.dart';
import 'storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  LicenseRegistry.addLicense(() async* {
    const lisanslar = [
      ('Lora', 'assets/fonts/OFL-Lora.txt'),
      ('Inter', 'assets/fonts/OFL-Inter.txt'),
      ('Amiri', 'assets/fonts/OFL-Amiri.txt'),
    ];
    for (final (ad, yol) in lisanslar) {
      try {
        final metin = await rootBundle.loadString(yol);
        yield LicenseEntryWithLineBreaks([ad], metin);
      } catch (_) {}
    }
  });

  await StorageService.init();

  final data = StorageService.loadAllSync();
  final kaydedilenDil = data['language'] as String?;
  final dispatcher = WidgetsBinding.instance.platformDispatcher;
  final dil = LanguageManager.baslangicDiliBelirle(
    kayitliDil: kaydedilenDil,
    sistemLocale: dispatcher.locale,
    sistemLokalleri: dispatcher.locales,
  );
  LanguageManager.init(dil);

  runApp(const MyApp());

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      await NotificationService.init();
      await NotificationService.arkaPlanYenilemeGoreviniKaydet();

      if (!StorageService.flag('izin_istendi')) {
        await Future<void>.delayed(const Duration(seconds: 2));
        await NotificationService.requestPermissions();
        await StorageService.setFlag('izin_istendi', true);
      }

      if (StorageService.flag('izin_uyarisi_gosterildi')) return;
      final durum = await NotificationService.izinDurumu();
      if (durum == IzinDurumu.tamam) return;

      final messenger = appMessengerKey.currentState;
      if (messenger == null || !messenger.mounted) return;

      final controller = messenger.showSnackBar(
        SnackBar(
          content: Text(
            ceviri(durum == IzinDurumu.bildirimYok
                ? 'bildirim_izni_yok'
                : 'tam_alarm_izni_yok'),
            textDirection: metinYonu,
          ),
          duration: const Duration(seconds: 10),
          action: SnackBarAction(
            label: ceviri('ayarlar'),
            onPressed: () {
              if (durum == IzinDurumu.tamAlarmYok) {
                unawaited(
                  NotificationService.tamAlarmIzniIste().then<void>(
                    (_) {},
                    onError: (Object _) {},
                  ),
                );
              } else {
                unawaited(
                  openAppSettings().then<void>(
                    (_) {},
                    onError: (Object _) {},
                  ),
                );
              }
            },
          ),
        ),
      );
      await StorageService.setFlag('izin_uyarisi_gosterildi', true);
      Future<void>.delayed(const Duration(seconds: 10), () {
        try {
          controller.close();
        } catch (_) {}
      });
    } catch (e) {
      debugPrint('Başlangıç bildirim hazırlığı hatası: $e');
    }
  });
}
