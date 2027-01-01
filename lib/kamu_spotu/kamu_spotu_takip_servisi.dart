import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BirakmaTakibi {
  static const List<int> kilometreTaslari = [1, 3, 7, 30, 90];

  final String spotId;
  final DateTime baslangicZamani;
  final double gunlukMaliyet;

  BirakmaTakibi({
    required this.spotId,
    required this.baslangicZamani,
    double gunlukMaliyet = 0,
  }) : gunlukMaliyet = _guvenliMaliyet(gunlukMaliyet);

  Duration gecenSure(DateTime simdi) {
    if (!simdi.isAfter(baslangicZamani)) return Duration.zero;
    return simdi.difference(baslangicZamani);
  }

  int gecenGun(DateTime simdi) => gecenSure(simdi).inDays;

  int gecenSaat(DateTime simdi) => gecenSure(simdi).inHours;

  static double _guvenliMaliyet(double deger) =>
      (!deger.isFinite || deger < 0) ? 0.0 : deger;

  double birikenTasarruf(DateTime simdi) {
    if (!gunlukMaliyet.isFinite || gunlukMaliyet <= 0) return 0;
    final dakika = gecenSure(simdi).inMinutes;
    final sonuc = (dakika / (24 * 60)) * gunlukMaliyet;
    return sonuc.isFinite ? sonuc : 0;
  }

  int? ulasilanKilometreTasi(DateTime simdi) {
    final gun = gecenGun(simdi);
    int? ulasilan;
    for (final tas in kilometreTaslari) {
      if (gun >= tas) {
        ulasilan = tas;
      }
    }
    return ulasilan;
  }

  int? sonrakiKilometreTasi(DateTime simdi) {
    final gun = gecenGun(simdi);
    for (final tas in kilometreTaslari) {
      if (gun < tas) return tas;
    }
    return null;
  }

  BirakmaTakibi copyWith({
    DateTime? baslangicZamani,
    double? gunlukMaliyet,
  }) {
    return BirakmaTakibi(
      spotId: spotId,
      baslangicZamani: baslangicZamani ?? this.baslangicZamani,
      gunlukMaliyet: _guvenliMaliyet(gunlukMaliyet ?? this.gunlukMaliyet),
    );
  }

  Map<String, dynamic> toJson() => {
        'baslangicZamani': baslangicZamani.toUtc().toIso8601String(),
        'gunlukMaliyet': _guvenliMaliyet(gunlukMaliyet),
      };

  static BirakmaTakibi? tryFromJson(String spotId, Map<String, dynamic> json) {
    final hamTarih = json['baslangicZamani'];
    if (hamTarih is! String) return null;
    final tarih = DateTime.tryParse(hamTarih);
    if (tarih == null) return null;
    final hamMaliyet = json['gunlukMaliyet'];
    final maliyet = hamMaliyet is num ? hamMaliyet.toDouble() : 0.0;
    return BirakmaTakibi(
      spotId: spotId,
      baslangicZamani: tarih,
      gunlukMaliyet: _guvenliMaliyet(maliyet),
    );
  }

  factory BirakmaTakibi.fromJson(String spotId, Map<String, dynamic> json) {
    final cozulmus = tryFromJson(spotId, json);
    if (cozulmus != null) return cozulmus;
    throw const FormatException('Geçersiz baslangicZamani');
  }
}

class KamuSpotuTakipServisi {
  KamuSpotuTakipServisi._();

  static const String _kKaydedilenler = 'kamu_spotu_kaydedilenler';
  static const String _kTamamlananAdimlar = 'kamu_spotu_tamamlanan_adimlar';
  static const String _kBirakmaTakibi = 'kamu_spotu_birakma_takibi';

  static SharedPreferences? _prefs;
  static Future<void>? _initFuture;
  static Future<void>? _yazmaSirasi;
  static int _nesil = 0;
  static Set<String>? _kaydedilenlerCache;
  static Map<String, Set<int>>? _adimlarCache;
  static Map<String, BirakmaTakibi>? _takiplerCache;
  static Map<String, Object?> _bozukHamTakipler = <String, Object?>{};

  static final ValueNotifier<int> degisimNotifier = ValueNotifier<int>(0);

  static bool get hazir => _prefs != null;

  static Future<void> init() async {
    if (_prefs != null) {
      _onbellegiYukle();
      return;
    }
    final mevcut = _initFuture;
    if (mevcut != null) {
      await mevcut;
      return;
    }
    final nesil = _nesil;
    late final Future<void> islem;
    islem = _initDahili(nesil).whenComplete(() {
      if (identical(_initFuture, islem)) {
        _initFuture = null;
      }
    });
    _initFuture = islem;
    await islem;
  }

  static Future<void> _initDahili(int nesil) async {
    final prefs = await SharedPreferences.getInstance();
    if (nesil != _nesil) return;
    _prefs = prefs;
    _onbellegiYukle();
  }

  static Future<T> _siradaYaz<T>(Future<T> Function() islem) async {
    final onceki = _yazmaSirasi;
    final tamamlayici = Completer<void>();
    _yazmaSirasi = tamamlayici.future;
    if (onceki != null) {
      try {
        await onceki;
      } catch (_) {}
    }
    try {
      return await islem();
    } finally {
      if (identical(_yazmaSirasi, tamamlayici.future)) {
        _yazmaSirasi = null;
      }
      if (!tamamlayici.isCompleted) {
        tamamlayici.complete();
      }
    }
  }

  static Future<void> reload() {
    return _siradaYaz(() async {
      await init();
      await _prefs!.reload();
      _onbellegiSifirla();
      _onbellegiYukle();
      degisimNotifier.value++;
    });
  }

  @visibleForTesting
  static void debugReset() {
    _nesil++;
    _prefs = null;
    _initFuture = null;
    _yazmaSirasi = null;
    _onbellegiSifirla();
    degisimNotifier.value = 0;
  }

  static void _onbellegiSifirla() {
    _kaydedilenlerCache = null;
    _adimlarCache = null;
    _takiplerCache = null;
    _bozukHamTakipler = <String, Object?>{};
  }

  static void _onbellegiYukle() {
    final prefs = _prefs;
    if (prefs == null) return;

    if (_kaydedilenlerCache == null) {
      final sonuc = <String>{};
      try {
        final Object? hamKaydedilen = prefs.get(_kKaydedilenler);
        if (hamKaydedilen is List) {
          for (final eleman in hamKaydedilen) {
            if (eleman is String) {
              sonuc.add(eleman);
            }
          }
        }
      } catch (_) {}
      _kaydedilenlerCache = sonuc;
    }

    if (_adimlarCache == null) {
      final sonuc = <String, Set<int>>{};
      try {
        final Object? hamAdimlar = prefs.get(_kTamamlananAdimlar);
        if (hamAdimlar is String && hamAdimlar.isNotEmpty) {
          final cozulmus = jsonDecode(hamAdimlar);
          if (cozulmus is Map<String, dynamic>) {
            for (final entry in cozulmus.entries) {
              if (entry.value is List) {
                final indeksler = <int>{};
                for (final eleman in entry.value as List) {
                  if (eleman is int && eleman >= 0) {
                    indeksler.add(eleman);
                  }
                }
                if (indeksler.isNotEmpty) {
                  sonuc[entry.key] = indeksler;
                }
              }
            }
          }
        }
      } catch (_) {}
      _adimlarCache = sonuc;
    }

    if (_takiplerCache == null) {
      final sonuc = <String, BirakmaTakibi>{};
      final bozuklar = <String, Object?>{};
      try {
        final Object? hamTakipler = prefs.get(_kBirakmaTakibi);
        if (hamTakipler is String && hamTakipler.isNotEmpty) {
          final cozulmus = jsonDecode(hamTakipler);
          if (cozulmus is Map<String, dynamic>) {
            for (final entry in cozulmus.entries) {
              if (entry.value is Map<String, dynamic>) {
                final takip = BirakmaTakibi.tryFromJson(
                  entry.key,
                  entry.value as Map<String, dynamic>,
                );
                if (takip != null) {
                  sonuc[entry.key] = takip;
                } else {
                  bozuklar[entry.key] = entry.value;
                }
              } else {
                bozuklar[entry.key] = entry.value;
              }
            }
          }
        }
      } catch (_) {}
      _takiplerCache = sonuc;
      _bozukHamTakipler = bozuklar;
    }
  }

  static Future<SharedPreferences> _getPrefs() async {
    await init();
    return _prefs!;
  }

  static Set<String> kaydedilenler() {
    _onbellegiYukle();
    return Set<String>.unmodifiable(_kaydedilenlerCache ?? const <String>{});
  }

  static bool kayitliMi(String spotId) {
    _onbellegiYukle();
    return _kaydedilenlerCache?.contains(spotId) ?? false;
  }

  static Future<bool> kayitDegistir(String spotId) {
    return _siradaYaz(() async {
      final prefs = await _getPrefs();
      final set = _kaydedilenlerCache ??= <String>{};
      final eklendi = !set.contains(spotId);
      if (eklendi) {
        set.add(spotId);
      } else {
        set.remove(spotId);
      }
      await prefs.setStringList(_kKaydedilenler, set.toList()..sort());
      degisimNotifier.value++;
      return eklendi;
    });
  }

  static Set<int> tamamlananAdimlar(String spotId) {
    _onbellegiYukle();
    final set = _adimlarCache?[spotId];
    if (set == null) return const <int>{};
    return Set<int>.unmodifiable(set);
  }

  static Future<bool> adimDegistir(String spotId, int adimIndex) {
    if (adimIndex < 0) return Future<bool>.value(false);
    return _siradaYaz(() async {
      final prefs = await _getPrefs();
      final harita = _adimlarCache ??= <String, Set<int>>{};
      final set = harita.putIfAbsent(spotId, () => <int>{});
      final tamamlandi = !set.contains(adimIndex);
      if (tamamlandi) {
        set.add(adimIndex);
      } else {
        set.remove(adimIndex);
        if (set.isEmpty) {
          harita.remove(spotId);
        }
      }
      await _adimlariKaydet(prefs, harita);
      degisimNotifier.value++;
      return tamamlandi;
    });
  }

  static Future<void> _adimlariKaydet(
    SharedPreferences prefs,
    Map<String, Set<int>> harita,
  ) async {
    final jsonMap = <String, List<int>>{};
    for (final entry in harita.entries) {
      if (entry.value.isNotEmpty) {
        jsonMap[entry.key] = entry.value.toList()..sort();
      }
    }
    await prefs.setString(_kTamamlananAdimlar, jsonEncode(jsonMap));
  }

  static List<BirakmaTakibi> aktifTakipler() {
    _onbellegiYukle();
    final harita = _takiplerCache;
    if (harita == null || harita.isEmpty) return const <BirakmaTakibi>[];
    final liste = harita.values.toList()
      ..sort((a, b) => a.baslangicZamani.compareTo(b.baslangicZamani));
    return List<BirakmaTakibi>.unmodifiable(liste);
  }

  static BirakmaTakibi? takipBul(String spotId) {
    _onbellegiYukle();
    return _takiplerCache?[spotId];
  }

  static Future<void> takipBaslat(
    String spotId, {
    double gunlukMaliyet = 0,
  }) {
    return _siradaYaz(() async {
      final prefs = await _getPrefs();
      final yeniHarita = Map<String, BirakmaTakibi>.from(
        _takiplerCache ?? const <String, BirakmaTakibi>{},
      );
      yeniHarita[spotId] = BirakmaTakibi(
        spotId: spotId,
        baslangicZamani: DateTime.now(),
        gunlukMaliyet: BirakmaTakibi._guvenliMaliyet(gunlukMaliyet),
      );
      await _takipleriKaydet(prefs, yeniHarita, kaldirilanId: spotId);
      _bozukHamTakipler.remove(spotId);
      _takiplerCache = yeniHarita;
      degisimNotifier.value++;
    });
  }

  static Future<void> takipSifirla(String spotId) {
    return _siradaYaz(() async {
      final prefs = await _getPrefs();
      final yeniHarita = Map<String, BirakmaTakibi>.from(
        _takiplerCache ?? const <String, BirakmaTakibi>{},
      );
      final mevcut = yeniHarita[spotId];
      yeniHarita[spotId] = BirakmaTakibi(
        spotId: spotId,
        baslangicZamani: DateTime.now(),
        gunlukMaliyet: BirakmaTakibi._guvenliMaliyet(mevcut?.gunlukMaliyet ?? 0),
      );
      await _takipleriKaydet(prefs, yeniHarita, kaldirilanId: spotId);
      _bozukHamTakipler.remove(spotId);
      _takiplerCache = yeniHarita;
      degisimNotifier.value++;
    });
  }

  static Future<void> takipKaldir(String spotId) {
    return _siradaYaz(() async {
      final prefs = await _getPrefs();
      final yeniHarita = Map<String, BirakmaTakibi>.from(
        _takiplerCache ?? const <String, BirakmaTakibi>{},
      );
      final gecerliSilindi = yeniHarita.remove(spotId) != null;
      final bozukVardi = _bozukHamTakipler.containsKey(spotId);
      if (gecerliSilindi || bozukVardi) {
        await _takipleriKaydet(prefs, yeniHarita, kaldirilanId: spotId);
        _bozukHamTakipler.remove(spotId);
        _takiplerCache = yeniHarita;
        degisimNotifier.value++;
      }
    });
  }

  static Future<void> _takipleriKaydet(
    SharedPreferences prefs,
    Map<String, BirakmaTakibi> harita, {
    String? kaldirilanId,
  }) async {
    final jsonMap = <String, Object?>{};
    for (final entry in _bozukHamTakipler.entries) {
      if (entry.key != kaldirilanId && !harita.containsKey(entry.key)) {
        jsonMap[entry.key] = entry.value;
      }
    }
    for (final entry in harita.entries) {
      jsonMap[entry.key] = entry.value.toJson();
    }
    await prefs.setString(_kBirakmaTakibi, jsonEncode(jsonMap));
  }
}
