import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// İndirilen APK'yı Android paket kurucusuna devreder.
///
/// Android tarafında `MainActivity.kt` içindeki MethodChannel, bilinmeyen
/// kaynaklardan kurulum izni yoksa önce ilgili ayar ekranını açar.
class ApkKurucu {
  ApkKurucu._();

  static const MethodChannel _kanal = MethodChannel('zikirmatik/guncelleme');

  static Future<bool> kur(File dosya) async {
    if (!Platform.isAndroid) return false;

    try {
      final sonuc = await _kanal.invokeMethod<bool>('apkKur', {
        'yol': dosya.path,
      });
      return sonuc ?? false;
    } on PlatformException catch (hata) {
      debugPrint('APK kurulumu başlatılamadı: $hata');
      return false;
    }
  }
}
