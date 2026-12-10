import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'build_config.dart';

/// `major.minor.patch` biçimindeki bir uygulama sürümü.
class Surum implements Comparable<Surum> {
  const Surum(this.major, this.minor, this.patch);

  final int major;
  final int minor;
  final int patch;

  /// `v1.2.3`, `1.2.3+45` ve `1.2.3-beta` gibi etiketleri ayrıştırır.
  static Surum? ayristir(String? ham) {
    if (ham == null) return null;

    var temiz = ham.trim().toLowerCase();
    if (temiz.startsWith('v')) temiz = temiz.substring(1);

    final arti = temiz.indexOf('+');
    if (arti >= 0) temiz = temiz.substring(0, arti);

    final tire = temiz.indexOf('-');
    if (tire >= 0) temiz = temiz.substring(0, tire);

    final parcalar = temiz.split('.');
    if (parcalar.length != 3) return null;

    final sayilar = <int>[];
    for (final parca in parcalar) {
      final sayi = int.tryParse(parca);
      if (sayi == null || sayi < 0) return null;
      sayilar.add(sayi);
    }

    return Surum(sayilar[0], sayilar[1], sayilar[2]);
  }

  int karsilastir(Surum diger) {
    if (major != diger.major) return major.compareTo(diger.major);
    if (minor != diger.minor) return minor.compareTo(diger.minor);
    return patch.compareTo(diger.patch);
  }

  @override
  int compareTo(Surum other) => karsilastir(other);

  @override
  bool operator ==(Object other) =>
      other is Surum &&
      other.major == major &&
      other.minor == minor &&
      other.patch == patch;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}

/// `a` sürümü `b` sürümünden yeni ise pozitif, eşitse 0, eskiyse negatif
/// döner. Ayrıştırılamayan sürümlerde 0 döner.
int surumKarsilastir(String a, String b) {
  final sol = Surum.ayristir(a);
  final sag = Surum.ayristir(b);
  if (sol == null || sag == null) return 0;
  return sol.karsilastir(sag);
}

/// [yeni] sürümü [mevcut] sürümünden büyükse `true` döner.
bool dahaYeniSurumMu(String mevcut, String yeni) =>
    surumKarsilastir(yeni, mevcut) > 0;

/// GitHub Releases üzerinden bulunan bir güncelleme.
class GuncellemeBilgisi {
  const GuncellemeBilgisi({required this.surum, required this.apkUrl});

  final String surum;
  final String apkUrl;

  @override
  bool operator ==(Object other) =>
      other is GuncellemeBilgisi &&
      other.surum == surum &&
      other.apkUrl == apkUrl;

  @override
  int get hashCode => Object.hash(surum, apkUrl);

  @override
  String toString() => 'GuncellemeBilgisi($surum, $apkUrl)';
}

/// GitHub Releases API'sinden en son sürümü okuyan ve indirme akışını yöneten
/// servis. 24 saatte en fazla bir ağ kontrolü yapılır.
class GuncellemeServisi {
  GuncellemeServisi({http.Client? client, DateTime Function()? saat})
    : _client = client ?? http.Client(),
      _saat = saat ?? DateTime.now;

  static const String repoUrl =
      'https://api.github.com/repos/yunsemrd/Zikirmatik/releases/latest';
  static const Duration kontrolZamanAsimi = Duration(seconds: 5);
  static const Duration onbellekSuresi = Duration(hours: 24);

  static const String _kSonKontrol = 'guncelleme_son_kontrol';
  static const String _kSonSurum = 'guncelleme_son_surum';
  static const String _kSonApk = 'guncelleme_son_apk';

  static const String guncellemeDosyaAdi = 'zikirmatik_update.apk';

  static final ValueNotifier<GuncellemeBilgisi?> guncellemeNotifier =
      ValueNotifier<GuncellemeBilgisi?>(null);

  static bool _arkaPlanKontrolSuruyor = false;

  final http.Client _client;
  final DateTime Function() _saat;

  /// Önbellek tazeyse ağa çıkmadan sonucu döner. Hata veya internet yoksa
  /// istisna fırlatmaz, sessizce `null` döner.
  Future<GuncellemeBilgisi?> kontrolEt({
    required String mevcutSurum,
    bool zorla = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final simdi = _saat().millisecondsSinceEpoch;
    final sonKontrol = prefs.getInt(_kSonKontrol);
    final taze =
        sonKontrol != null &&
        simdi >= sonKontrol &&
        simdi - sonKontrol < onbellekSuresi.inMilliseconds;

    if (!zorla && taze) {
      return _degerlendir(
        prefs.getString(_kSonSurum),
        prefs.getString(_kSonApk),
        mevcutSurum,
      );
    }

    // Başarısız denemelerde de zaman damgasını yaz; böylece 24 saat içinde
    // tekrar tekrar ağa çıkılmaz.
    await prefs.setInt(_kSonKontrol, simdi);

    try {
      final yanit = await _client
          .get(
            Uri.parse(repoUrl),
            headers: const {
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'Zikirmatik',
            },
          )
          .timeout(kontrolZamanAsimi);

      if (yanit.statusCode != 200) return null;

      final govde = jsonDecode(utf8.decode(yanit.bodyBytes));
      if (govde is! Map<String, dynamic>) return null;

      final etiket = govde['tag_name'];
      if (etiket is! String) return null;

      final apkUrl = apkUrlSec(govde['assets']);
      if (apkUrl == null) {
        await prefs.remove(_kSonSurum);
        await prefs.remove(_kSonApk);
        return null;
      }

      await prefs.setString(_kSonSurum, etiket);
      await prefs.setString(_kSonApk, apkUrl);
      return _degerlendir(etiket, apkUrl, mevcutSurum);
    } catch (_) {
      // İnternet yok / zaman aşımı / geçersiz JSON: sessizce geç.
      return null;
    }
  }

  static GuncellemeBilgisi? _degerlendir(
    String? etiket,
    String? apkUrl,
    String mevcutSurum,
  ) {
    if (etiket == null || apkUrl == null || apkUrl.isEmpty) return null;

    final yeni = Surum.ayristir(etiket);
    final mevcut = Surum.ayristir(mevcutSurum);
    if (yeni == null || mevcut == null) return null;
    if (yeni.karsilastir(mevcut) <= 0) return null;

    return GuncellemeBilgisi(surum: yeni.toString(), apkUrl: apkUrl);
  }

  /// `assets` listesindeki ilk `.apk` dosyasının indirme adresini döner.
  static String? apkUrlSec(Object? assets) {
    if (assets is! List) return null;

    for (final oge in assets) {
      if (oge is! Map) continue;

      final url = oge['browser_download_url'];
      if (url is! String || url.isEmpty) continue;

      final ad = oge['name'];
      final adMetni = ad is String && ad.isNotEmpty
          ? ad
          : (Uri.tryParse(url)?.path ?? '');
      if (adMetni.toLowerCase().endsWith('.apk')) return url;
    }

    return null;
  }

  /// Uygulama açılışında çağrılır; sonucu [guncellemeNotifier] üzerinden
  /// Drawer'a bildirir. Aynı anda yalnızca bir arka plan kontrolü çalışır.
  static Future<GuncellemeBilgisi?> arkaPlandaKontrolEt({
    required String mevcutSurum,
    GuncellemeServisi? servis,
    bool zorla = false,
  }) async {
    // F-Droid sürümünde güncellemeler F-Droid tarafından dağıtılır.
    if (fdroidDerlemesi) return null;
    if (_arkaPlanKontrolSuruyor) return null;
    _arkaPlanKontrolSuruyor = true;

    final kullanilan = servis ?? GuncellemeServisi();
    try {
      final bilgi = await kullanilan.kontrolEt(
        mevcutSurum: mevcutSurum,
        zorla: zorla,
      );
      guncellemeNotifier.value = bilgi;
      return bilgi;
    } catch (_) {
      return null;
    } finally {
      _arkaPlanKontrolSuruyor = false;
      if (servis == null) kullanilan.kapat();
    }
  }

  void kapat() => _client.close();

  @visibleForTesting
  static void debugReset() {
    guncellemeNotifier.value = null;
    _arkaPlanKontrolSuruyor = false;
  }

  @visibleForTesting
  static Future<void> debugOnbellegiTemizle() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSonKontrol);
    await prefs.remove(_kSonSurum);
    await prefs.remove(_kSonApk);
  }
}

/// İndirme iptal edildiğinde fırlatılır.
class GuncellemeIptal implements Exception {
  const GuncellemeIptal();

  @override
  String toString() => 'GuncellemeIptal';
}

/// Diyalogdan bağımsız, test edilebilir indirme sözleşmesi.
abstract interface class IndirmeGorevi {
  Future<void> basla({required void Function(double ilerleme) ilerleme});

  Future<void> iptalEt();
}

/// `.apk` dosyasını HTTP akışıyla hedef dosyaya indirir. [iptalEt] çağrılınca
/// akış durdurulur ve yarım kalan dosya silinir.
class GuncellemeIndirme implements IndirmeGorevi {
  GuncellemeIndirme({
    required this.url,
    required this.hedefDosya,
    http.Client? client,
    Duration zamanAsimi = const Duration(seconds: 60),
  }) : _client = client ?? http.Client(),
       _kendiClient = client == null,
       _zamanAsimi = zamanAsimi;

  final String url;
  final File hedefDosya;

  final http.Client _client;
  final bool _kendiClient;
  final Duration _zamanAsimi;

  StreamSubscription<List<int>>? _abonelik;
  IOSink? _sink;
  Completer<void>? _tamam;
  bool _iptal = false;
  bool _baslatildi = false;

  @override
  Future<void> basla({required void Function(double ilerleme) ilerleme}) async {
    if (_baslatildi) {
      throw StateError('İndirme zaten başlatıldı.');
    }
    _baslatildi = true;

    final tamam = Completer<void>();
    _tamam = tamam;

    try {
      final yanit = await _client
          .send(http.Request('GET', Uri.parse(url)))
          .timeout(_zamanAsimi);

      if (_iptal) {
        await yanit.stream.drain<void>();
        throw const GuncellemeIptal();
      }

      if (yanit.statusCode < 200 || yanit.statusCode >= 300) {
        throw http.ClientException(
          'APK indirilemedi (HTTP ${yanit.statusCode}).',
          Uri.parse(url),
        );
      }

      final toplam = yanit.contentLength ?? 0;
      await hedefDosya.create(recursive: true);
      final sink = hedefDosya.openWrite();
      _sink = sink;
      var alinan = 0;

      _abonelik = yanit.stream.listen(
        (parca) {
          if (_iptal) return;
          sink.add(parca);
          alinan += parca.length;
          final oran = toplam > 0 ? (alinan / toplam).clamp(0.0, 1.0) : 0.0;
          ilerleme(oran);
        },
        onDone: () {
          if (!tamam.isCompleted) tamam.complete();
        },
        onError: (Object hata, StackTrace yigin) {
          if (!tamam.isCompleted) tamam.completeError(hata, yigin);
        },
        cancelOnError: true,
      );

      await tamam.future;

      if (_iptal) throw const GuncellemeIptal();

      ilerleme(1.0);
      await _sink?.flush();
      await _sink?.close();
      _sink = null;
    } catch (_) {
      await _temizleVeSil();
      rethrow;
    } finally {
      await _abonelik?.cancel();
      _abonelik = null;
      if (_kendiClient) _client.close();
    }
  }

  @override
  Future<void> iptalEt() async {
    if (_iptal) return;
    _iptal = true;

    try {
      await _abonelik?.cancel();
    } catch (_) {}
    _abonelik = null;

    final tamam = _tamam;
    if (tamam != null && !tamam.isCompleted) tamam.complete();

    await _temizleVeSil();
  }

  Future<void> _temizleVeSil() async {
    final sink = _sink;
    _sink = null;
    if (sink != null) {
      try {
        await sink.flush();
      } catch (_) {}
      try {
        await sink.close();
      } catch (_) {}
    }

    try {
      if (await hedefDosya.exists()) await hedefDosya.delete();
    } catch (_) {}
  }
}
