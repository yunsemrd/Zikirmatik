import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

enum KonumIzni { izinli, reddedildi, kaliciRed }

class KonumBilgisi {
  const KonumBilgisi({
    required this.lat,
    required this.lon,
    required this.zaman,
    this.dogruluk,
    this.saglayici = '',
  });

  final double lat;
  final double lon;

  final double? dogruluk;

  final DateTime zaman;

  final String saglayici;
}

class KonumServisiKapali implements Exception {
  const KonumServisiKapali();

  @override
  String toString() => 'KonumServisiKapali';
}

class KonumIzniYok implements Exception {
  const KonumIzniYok();

  @override
  String toString() => 'KonumIzniYok';
}

class KonumServisi {
  KonumServisi._();

  static const MethodChannel _kanal = MethodChannel('zikirmatik/konum');

  static const Duration kanalZamanAsimi = Duration(seconds: 14);
  static const Duration kisaKanalZamanAsimi = Duration(seconds: 5);

  @visibleForTesting
  static Future<bool> Function()? debugServisEtkinMi;

  @visibleForTesting
  static Future<KonumIzni> Function()? debugIzinDurumu;

  @visibleForTesting
  static Future<KonumIzni> Function()? debugIzinIste;

  @visibleForTesting
  static Future<KonumBilgisi?> Function()? debugGuncelKonum;

  @visibleForTesting
  static void debugReset() {
    debugServisEtkinMi = null;
    debugIzinDurumu = null;
    debugIzinIste = null;
    debugGuncelKonum = null;
  }

  static bool get _androidMi => !kIsWeb && Platform.isAndroid;

  static Future<bool> servisEtkinMi() async {
    if (debugServisEtkinMi != null) return debugServisEtkinMi!();
    if (!_androidMi) return false;
    try {
      final sonuc = await _kanal
          .invokeMethod<bool>('servisEtkin')
          .timeout(kisaKanalZamanAsimi);
      return sonuc ?? false;
    } on TimeoutException {
      return false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<KonumIzni> izinDurumu() async {
    if (debugIzinDurumu != null) return debugIzinDurumu!();
    final durum = await Permission.location.status;
    return _izneCevir(durum);
  }

  static Future<KonumIzni> izinIste() async {
    if (debugIzinIste != null) return debugIzinIste!();
    final durum = await Permission.location.request();
    return _izneCevir(durum);
  }

  static KonumIzni _izneCevir(PermissionStatus durum) {
    if (durum.isGranted || durum.isLimited) return KonumIzni.izinli;
    if (durum.isPermanentlyDenied || durum.isRestricted) {
      return KonumIzni.kaliciRed;
    }
    return KonumIzni.reddedildi;
  }

  static Future<KonumBilgisi?> sonBilinenKonum() async {
    if (!_androidMi) return null;
    try {
      final harita = await _kanal
          .invokeMapMethod<String, dynamic>('sonKonum')
          .timeout(kisaKanalZamanAsimi);
      return _haritadanCoz(harita);
    } on TimeoutException {
      return null;
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  static Future<KonumBilgisi?> guncelKonum() async {
    if (debugGuncelKonum != null) return debugGuncelKonum!();
    if (!_androidMi) throw const KonumServisiKapali();
    try {
      final harita = await _kanal
          .invokeMapMethod<String, dynamic>('guncelKonum')
          .timeout(kanalZamanAsimi);
      return _haritadanCoz(harita);
    } on TimeoutException {
      try {
        unawaited(
          _kanal.invokeMethod<void>('konumIptal').catchError((Object _) {}),
        );
      } catch (_) {}
      rethrow;
    } on PlatformException catch (hata) {
      if (hata.code == 'konum_izni_yok') throw const KonumIzniYok();
      throw const KonumServisiKapali();
    } on MissingPluginException {
      throw const KonumServisiKapali();
    }
  }

  static KonumBilgisi? _haritadanCoz(Map<String, dynamic>? harita) {
    if (harita == null) return null;

    final double? lat = (harita['lat'] as num?)?.toDouble();
    final double? lon = (harita['lon'] as num?)?.toDouble();
    if (lat == null || lon == null) return null;
    if (!lat.isFinite || !lon.isFinite) return null;
    if (lat < -90 || lat > 90 || lon < -180 || lon > 180) return null;

    final int? zamanMs = (harita['zaman'] as num?)?.toInt();
    return KonumBilgisi(
      lat: lat,
      lon: lon,
      dogruluk: (harita['dogruluk'] as num?)?.toDouble(),
      zaman: zamanMs == null
          ? DateTime.now()
          : DateTime.fromMillisecondsSinceEpoch(zamanMs),
      saglayici: (harita['saglayici'] as String?) ?? '',
    );
  }
}
