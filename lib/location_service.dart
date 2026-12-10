import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// Kullanıcının konum izni durumu.
enum KonumIzni { izinli, reddedildi, kaliciRed }

/// Cihazdan alınan bir konum ölçümü.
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

  /// Metre cinsinden yatay doğruluk; bilinmiyorsa `null`.
  final double? dogruluk;

  /// Ölçümün alındığı zaman.
  final DateTime zaman;

  /// Ölçümü üreten Android sağlayıcısı (`gps`, `network`, `passive`).
  final String saglayici;
}

/// Konum servisi kapalıyken veya platform desteklenmiyorken fırlatılır.
class KonumServisiKapali implements Exception {
  const KonumServisiKapali();

  @override
  String toString() => 'KonumServisiKapali';
}

/// Konum izni verilmediğinde fırlatılır.
class KonumIzniYok implements Exception {
  const KonumIzniYok();

  @override
  String toString() => 'KonumIzniYok';
}

/// Google Play Services gerektirmeyen, cihaz üzerindeki Android
/// `LocationManager` sağlayıcılarını (GPS + ağ) kullanan konum servisi.
///
/// Kıble yönü ve şehir bulma için yalnızca koordinat gerekir; bu yüzden
/// özel bir Kotlin kanalı (`zikirmatik/konum`) üzerinden çalışır.
class KonumServisi {
  KonumServisi._();

  static const MethodChannel _kanal = MethodChannel('zikirmatik/konum');

  /// Kotlin tarafı 12 saniye sonra son bilinen konumu döner. Kanal yanıt
  /// vermezse uygulamanın kilitlenmemesi için ek güvenlik payı bırakılır.
  static const Duration kanalZamanAsimi = Duration(seconds: 14);

  static bool get _androidMi => !kIsWeb && Platform.isAndroid;

  /// Cihazda GPS veya ağ konum sağlayıcısı açık mı?
  static Future<bool> servisEtkinMi() async {
    if (!_androidMi) return false;
    try {
      final sonuc = await _kanal.invokeMethod<bool>('servisEtkin');
      return sonuc ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Mevcut konum iznini döner; kullanıcıya pencere göstermez.
  static Future<KonumIzni> izinDurumu() async {
    final durum = await Permission.location.status;
    return _izneCevir(durum);
  }

  /// Gerekirse konum izni ister.
  static Future<KonumIzni> izinIste() async {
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

  /// Cihazda önbellekte tutulan son konumu döner (yoksa `null`).
  static Future<KonumBilgisi?> sonBilinenKonum() async {
    if (!_androidMi) return null;
    try {
      final harita = await _kanal.invokeMapMethod<String, dynamic>('sonKonum');
      return _haritadanCoz(harita);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// GPS ve ağ sağlayıcılarını yarıştırıp ilk gelen konumu döner.
  ///
  /// Kotlin tarafı 12 saniye içinde sonuç bulamazsa son bilinen konuma düşer,
  /// o da yoksa `null` döner. İzin yoksa [KonumIzniYok], kanal kullanılamıyorsa
  /// [KonumServisiKapali] fırlatılır.
  static Future<KonumBilgisi?> guncelKonum() async {
    if (!_androidMi) throw const KonumServisiKapali();
    try {
      final harita = await _kanal
          .invokeMapMethod<String, dynamic>('guncelKonum')
          .timeout(kanalZamanAsimi);
      return _haritadanCoz(harita);
    } on TimeoutException {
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
