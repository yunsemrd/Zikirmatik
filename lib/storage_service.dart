import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme/app_theme.dart';

class StorageService {
  static SharedPreferences? _prefs;
  static Future<void>? _initFuture;
  static bool _initTamamlandi = false;

  static const String _kToplamZikir = 'toplam_zikir';
  static const String _kKapaliVakitler = 'kapali_vakitler';
  static const String _kSessizSaatler = 'sessiz_saatler';
  static const String _kSessizBaslangic = 'sessiz_baslangic';
  static const String _kSessizBitis = 'sessiz_bitis';
  static const String _kAyarSadelestirmeMigrasyon = 'ayar_sadelestirme_v1';
  static const String _kAyarSadelestirmeMigrasyonV2 = 'ayar_sadelestirme_v2';
  static const String _kAyarSadelestirmeMigrasyonV3 = 'ayar_sadelestirme_v3';
  static const String _kAyarSadelestirmeMigrasyonV4 = 'ayar_sadelestirme_v4';
  static const String _kAyarSadelestirmeMigrasyonV5 = 'ayar_sadelestirme_v5';
  static const String _kAyarSadelestirmeMigrasyonV6 = 'ayar_sadelestirme_v6';
  static const String _kAyarSadelestirmeMigrasyonV7 = 'ayar_sadelestirme_v7';

  static const List<String> _kaldirilanNisAnahtarlar = [
    _kYaziTipi,
    _kGeriSayimSaniye,
    _kArkaPlanKabe,
    _kAnimasyonAzalt,
    _kTitresimSiddeti,
    'zikir_varsayilan_hedef',
    'zikir_gunluk_hedef',
    'zikir_hedef_otomatik_sifirla',
    _kKuranDevam,
    _kHicriKaydirma,
    _kHesaplamaYontemi,
    _kMezhep,
    _kYuksekEnlem,
    _kSehirTurkiyeKapali,
    _kSehirSonUlkeAcik,
    _kCumaBildirimi,
    _kGununDuasiBildirim,
    _kGununDuasiSaat,
    _kVakitHatirlatmalari,
    _kHizliErisim,
    _kSaat24,
    _kTikSesi,
    _kYaziOlcegi,
    _kEkranAcik,
    _kEzanSesModu,
    'hatim_okunan_cuzler',
    'hatim_tamamlanan_sayi',
    'dua_favorileri',
    'dua_son_okunanlar',
    _kGununDuasiKart,
    _kGizliBolumler,
    _kKerahatGizle,
    _kBolumSirasi,
  ];

  static const int varsayilanSessizBaslangic = 23 * 60;
  static const int varsayilanSessizBitis = 6 * 60;

  static Future<void> init() {
    if (_initTamamlandi && _prefs != null) {
      return Future<void>.value();
    }
    final mevcut = _initFuture;
    if (mevcut != null) return mevcut;
    late final Future<void> gelecek;
    gelecek = () async {
      try {
        _prefs ??= await SharedPreferences.getInstance();
        await _ayarSadelestirmeMigrasyonuUygula(_prefs!);
        _gorunumNotifierlariGuncelle();
        _initTamamlandi = true;
      } catch (e, st) {
        if (identical(_initFuture, gelecek)) {
          _initFuture = null;
        }
        Error.throwWithStackTrace(e, st);
      }
    }();
    _initFuture = gelecek;
    return gelecek;
  }

  static String? _guvenliString(SharedPreferences prefs, String key) {
    try {
      final deger = prefs.get(key);
      return deger is String ? deger : null;
    } catch (_) {
      return null;
    }
  }

  static int? _guvenliInt(SharedPreferences prefs, String key) {
    try {
      final deger = prefs.get(key);
      return deger is int ? deger : null;
    } catch (_) {
      return null;
    }
  }

  static bool? _guvenliBool(SharedPreferences prefs, String key) {
    try {
      final deger = prefs.get(key);
      return deger is bool ? deger : null;
    } catch (_) {
      return null;
    }
  }

  static List<String>? _guvenliStringList(
    SharedPreferences prefs,
    String key,
  ) {
    try {
      final deger = prefs.get(key);
      if (deger is! List) return null;
      return <String>[
        for (final oge in deger)
          if (oge is String) oge,
      ];
    } catch (_) {
      return null;
    }
  }

  static Future<bool> _anahtarlariSil(
    SharedPreferences prefs,
    Iterable<String> anahtarlar,
  ) async {
    var tumSilindi = true;
    for (final anahtar in anahtarlar) {
      if (prefs.containsKey(anahtar) && !await prefs.remove(anahtar)) {
        tumSilindi = false;
      }
    }
    return tumSilindi;
  }

  static Future<void> _ayarSadelestirmeMigrasyonuUygula(
    SharedPreferences prefs,
  ) async {
    if (_guvenliBool(prefs, _kAyarSadelestirmeMigrasyon) != true) {
      final bildirimDegisti = prefs.containsKey(_kCumaBildirimi) ||
          prefs.containsKey(_kGununDuasiBildirim) ||
          prefs.containsKey(_kGununDuasiSaat) ||
          prefs.containsKey(_kVakitHatirlatmalari) ||
          prefs.containsKey(_kEzanSesModu) ||
          prefs.containsKey(_kHesaplamaYontemi) ||
          prefs.containsKey(_kMezhep) ||
          prefs.containsKey(_kYuksekEnlem) ||
          prefs.containsKey(_kHicriKaydirma);
      var tumSilindi = await _anahtarlariSil(prefs, _kaldirilanNisAnahtarlar);
      if (bildirimDegisti &&
          prefs.containsKey('son_bildirim_imzasi') &&
          !await prefs.remove('son_bildirim_imzasi')) {
        tumSilindi = false;
      }
      if (tumSilindi) {
        await prefs.setBool(_kAyarSadelestirmeMigrasyon, true);
        await prefs.setBool(_kAyarSadelestirmeMigrasyonV2, true);
        await prefs.setBool(_kAyarSadelestirmeMigrasyonV3, true);
        await prefs.setBool(_kAyarSadelestirmeMigrasyonV4, true);
        await prefs.setBool(_kAyarSadelestirmeMigrasyonV5, true);
        await prefs.setBool(_kAyarSadelestirmeMigrasyonV6, true);
        await prefs.setBool(_kAyarSadelestirmeMigrasyonV7, true);
      }
    }
    if (_guvenliBool(prefs, _kAyarSadelestirmeMigrasyonV2) != true) {
      final tumSilindi = await _anahtarlariSil(prefs, const [
        _kSaat24,
        _kTikSesi,
      ]);
      if (tumSilindi) {
        await prefs.setBool(_kAyarSadelestirmeMigrasyonV2, true);
      }
    }
    if (_guvenliBool(prefs, _kAyarSadelestirmeMigrasyonV3) != true) {
      final ezanDegisti = prefs.containsKey(_kEzanSesModu);
      var tumSilindi = await _anahtarlariSil(prefs, const [
        _kYaziOlcegi,
        _kEkranAcik,
        _kEzanSesModu,
      ]);
      if (ezanDegisti &&
          prefs.containsKey('son_bildirim_imzasi') &&
          !await prefs.remove('son_bildirim_imzasi')) {
        tumSilindi = false;
      }
      if (tumSilindi) {
        await prefs.setBool(_kAyarSadelestirmeMigrasyonV3, true);
      }
    }
    if (_guvenliBool(prefs, _kAyarSadelestirmeMigrasyonV4) != true) {
      final tumSilindi = await _anahtarlariSil(prefs, const [
        'hatim_okunan_cuzler',
        'hatim_tamamlanan_sayi',
      ]);
      if (tumSilindi) {
        await prefs.setBool(_kAyarSadelestirmeMigrasyonV4, true);
      }
    }
    if (_guvenliBool(prefs, _kAyarSadelestirmeMigrasyonV5) != true) {
      final gununDuasiBildirimiVardi =
          prefs.containsKey(_kGununDuasiBildirim) ||
              prefs.containsKey(_kGununDuasiSaat);
      var tumSilindi = await _anahtarlariSil(prefs, const [
        'dua_favorileri',
        'dua_son_okunanlar',
        _kGununDuasiKart,
        _kGununDuasiBildirim,
        _kGununDuasiSaat,
      ]);
      if (gununDuasiBildirimiVardi &&
          prefs.containsKey('son_bildirim_imzasi') &&
          !await prefs.remove('son_bildirim_imzasi')) {
        tumSilindi = false;
      }
      if (tumSilindi) {
        await prefs.setBool(_kAyarSadelestirmeMigrasyonV5, true);
      }
    }
    if (_guvenliBool(prefs, _kAyarSadelestirmeMigrasyonV6) != true) {
      final tumSilindi = await _anahtarlariSil(prefs, const [
        _kGizliBolumler,
        _kKerahatGizle,
        _kBolumSirasi,
      ]);
      if (tumSilindi) {
        await prefs.setBool(_kAyarSadelestirmeMigrasyonV6, true);
      }
    }
    if (_guvenliBool(prefs, _kAyarSadelestirmeMigrasyonV7) != true) {
      final vakitAyariDegisti = prefs.containsKey(_kHesaplamaYontemi) ||
          prefs.containsKey(_kMezhep) ||
          prefs.containsKey(_kYuksekEnlem) ||
          prefs.containsKey(_kHicriKaydirma);
      var tumSilindi = await _anahtarlariSil(prefs, const [
        _kHesaplamaYontemi,
        _kMezhep,
        _kYuksekEnlem,
        _kHicriKaydirma,
      ]);
      if (vakitAyariDegisti &&
          prefs.containsKey('son_bildirim_imzasi') &&
          !await prefs.remove('son_bildirim_imzasi')) {
        tumSilindi = false;
      }
      if (tumSilindi) {
        await prefs.setBool(_kAyarSadelestirmeMigrasyonV7, true);
      }
    }
  }

  static Future<void> reload() {
    return _siradaYaz(() async {
      final aktifInit = _initFuture;
      if (aktifInit != null) {
        await aktifInit;
      }
      if (_prefs == null) {
        await init();
        return;
      }
      late final Future<void> yenileme;
      yenileme = () async {
        try {
          await _prefs!.reload();
          await _ayarSadelestirmeMigrasyonuUygula(_prefs!);
          _gorunumNotifierlariGuncelle();
        } finally {
          if (identical(_initFuture, yenileme)) {
            _initFuture = null;
          }
        }
      }();
      _initFuture = yenileme;
      await yenileme;
    });
  }

  static void _gorunumNotifierlariGuncelle() {
    final renk = temaRengi();
    AppColors.temaRengiUygula(renk);
    temaRengiNotifier.value = renk;
  }

  static bool get hazir => _prefs != null;

  @visibleForTesting
  static void debugReset() {
    _prefs = null;
    _initFuture = null;
    _initTamamlandi = false;
    _depolamaYazmaSirasi = null;
    _gorunumNotifierlariGuncelle();
  }

  static Future<SharedPreferences> _getPrefs() async {
    await init();
    return _prefs!;
  }

  static const String varsayilanSehir = '__varsayilan_sehir__';

  static Map<String, dynamic> loadAllSync() {
    final prefs = _prefs;
    if (prefs == null) {
      return {
        'counter': 0,
        'zikir': "subhanallah",
        'city': varsayilanSehir,
        'language': null,
      };
    }
    return {
      'counter': _guvenliInt(prefs, 'Zikir Sayisi') ?? 0,
      'zikir': _guvenliString(prefs, 'zikir tipi') ?? "subhanallah",
      'city': _guvenliString(prefs, 'secili sehir') ?? varsayilanSehir,
      'language': _guvenliString(prefs, 'uygulama_dili'),
    };
  }

  static Future<Map<String, dynamic>> loadAll() async {
    await init();
    return loadAllSync();
  }

  static const String _kZikirSayaclari = 'zikir_sayaclari';
  static const String _kTesbihatDurum = 'tesbihat_durum';
  static const Duration tesbihatDevamSuresi = Duration(minutes: 30);

  static Map<String, int> zikirSayaclariSync() {
    final prefs = _prefs;
    if (prefs == null) return <String, int>{};
    final ham = _guvenliString(prefs, _kZikirSayaclari);
    final sonuc = <String, int>{};
    if (ham != null && ham.isNotEmpty) {
      try {
        final decoded = jsonDecode(ham);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final ad = entry.key.toString();
            final deger = entry.value;
            if (ad.isNotEmpty &&
                deger is num &&
                deger.isFinite &&
                deger >= 0 &&
                deger <= 9007199254740991) {
              sonuc[ad] = deger.toInt();
            }
          }
        }
      } catch (_) {}
    }
    if (sonuc.isEmpty) {
      final eskiSayac = _guvenliInt(prefs, 'Zikir Sayisi') ?? 0;
      if (eskiSayac > 0) {
        final aktifZikir = _guvenliString(prefs, 'zikir tipi') ?? 'subhanallah';
        sonuc[aktifZikir] = eskiSayac;
      }
    }
    return sonuc;
  }

  static int zikirSayaciFor(String zikir) {
    final harita = zikirSayaclariSync();
    if (harita.containsKey(zikir)) return harita[zikir]!;
    final prefs = _prefs;
    if (prefs == null) return 0;
    final aktifZikir = _guvenliString(prefs, 'zikir tipi') ?? 'subhanallah';
    if (zikir == aktifZikir) return _guvenliInt(prefs, 'Zikir Sayisi') ?? 0;
    return 0;
  }

  static Future<void>? _depolamaYazmaSirasi;

  static Future<T> _siradaYaz<T>(Future<T> Function() islem) async {
    final onceki = _depolamaYazmaSirasi;
    final tamamlayici = Completer<void>();
    _depolamaYazmaSirasi = tamamlayici.future;
    if (onceki != null) {
      try {
        await onceki;
      } catch (_) {}
    }
    try {
      return await islem();
    } finally {
      if (identical(_depolamaYazmaSirasi, tamamlayici.future)) {
        _depolamaYazmaSirasi = null;
      }
      if (!tamamlayici.isCompleted) {
        tamamlayici.complete();
      }
    }
  }

  static int? _jsonTamsayi(dynamic deger) {
    if (deger is int) return deger;
    if (deger is num && deger.isFinite && deger == deger.roundToDouble()) {
      return deger.toInt();
    }
    return null;
  }

  static Future<void> saveZikirSayaci(String zikir, int counter) {
    return _siradaYaz(() async {
      final temiz = counter < 0 ? 0 : counter;
      final prefs = await _getPrefs();
      final aktifZikir = _guvenliString(prefs, 'zikir tipi') ?? 'subhanallah';
      final harita = zikirSayaclariSync();
      harita[zikir] = temiz;
      await Future.wait([
        if (zikir == aktifZikir) prefs.setInt('Zikir Sayisi', temiz),
        prefs.setString(_kZikirSayaclari, jsonEncode(harita)),
      ]);
    });
  }

  static Future<void> saveZikirDurumu({
    required String aktifZikir,
    required Map<String, int> sayaclar,
    int? toplamZikir,
  }) {
    return _siradaYaz(() async {
      final prefs = await _getPrefs();
      final temizHarita = <String, int>{};
      for (final entry in sayaclar.entries) {
        if (entry.key.isNotEmpty) {
          temizHarita[entry.key] = entry.value < 0 ? 0 : entry.value;
        }
      }
      final aktifSayac = temizHarita[aktifZikir] ?? 0;
      temizHarita[aktifZikir] = aktifSayac;
      await Future.wait([
        prefs.setString('zikir tipi', aktifZikir),
        prefs.setInt('Zikir Sayisi', aktifSayac),
        prefs.setString(_kZikirSayaclari, jsonEncode(temizHarita)),
        if (toplamZikir != null)
          prefs.setInt(_kToplamZikir, toplamZikir < 0 ? 0 : toplamZikir),
      ]);
    });
  }

  @visibleForTesting
  static Future<void> saveCounter(int counter) {
    return _siradaYaz(() async {
      final temiz = counter < 0 ? 0 : counter;
      final prefs = await _getPrefs();
      final aktifZikir = _guvenliString(prefs, 'zikir tipi') ?? 'subhanallah';
      final harita = zikirSayaclariSync();
      harita[aktifZikir] = temiz;
      await Future.wait([
        prefs.setInt('Zikir Sayisi', temiz),
        prefs.setString(_kZikirSayaclari, jsonEncode(harita)),
      ]);
    });
  }

  static ({int adimIndex, List<int> sayaclar, int zamanMs})?
  tesbihatDurumuSync({DateTime? simdi, int adimSayisi = 7}) {
    final prefs = _prefs;
    if (prefs == null) return null;
    final ham = _guvenliString(prefs, _kTesbihatDurum);
    if (ham == null || ham.isEmpty) return null;
    try {
      final decoded = jsonDecode(ham);
      if (decoded is! Map) return null;
      final adim = _jsonTamsayi(decoded['adim']);
      final sayaclarHam = decoded['sayaclar'];
      final zamanMs = _jsonTamsayi(decoded['zaman']);
      if (adim == null ||
          adim < 0 ||
          adim >= adimSayisi ||
          sayaclarHam is! List ||
          sayaclarHam.length != adimSayisi ||
          zamanMs == null) {
        return null;
      }
      final sayaclar = <int>[];
      for (final oge in sayaclarHam) {
        final sayi = _jsonTamsayi(oge);
        if (sayi == null || sayi < 0) return null;
        sayaclar.add(sayi);
      }
      if (adim == 0 && sayaclar.every((s) => s == 0)) return null;
      final fark = (simdi ?? DateTime.now()).millisecondsSinceEpoch - zamanMs;
      if (fark < 0 || fark > tesbihatDevamSuresi.inMilliseconds) {
        return null;
      }
      return (adimIndex: adim, sayaclar: sayaclar, zamanMs: zamanMs);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveTesbihatDurumu({
    required int adimIndex,
    required List<int> sayaclar,
    DateTime? simdi,
  }) {
    return _siradaYaz(() async {
      final prefs = await _getPrefs();
      final zamanMs = (simdi ?? DateTime.now()).millisecondsSinceEpoch;
      await prefs.setString(
        _kTesbihatDurum,
        jsonEncode({
          'adim': adimIndex,
          'sayaclar': sayaclar,
          'zaman': zamanMs,
        }),
      );
    });
  }

  static Future<void> clearTesbihatDurumu() {
    return _siradaYaz(() async {
      final prefs = await _getPrefs();
      await prefs.remove(_kTesbihatDurum);
    });
  }

  @visibleForTesting
  static Future<void> saveZikir(String zikir) {
    return _siradaYaz(() async {
      final prefs = await _getPrefs();
      await prefs.setString('zikir tipi', zikir);
    });
  }

  static Future<void> saveCity(String city) async {
    final prefs = await _getPrefs();
    await prefs.setString('secili sehir', city);
  }

  static Future<void> saveLanguage(String languageCode) async {
    final prefs = await _getPrefs();
    await prefs.setString('uygulama_dili', languageCode);
  }

  static const String _kIngilizceKuranSonSayfa = 'ingilizce_kuran_son_sayfa';
  static const String _kArapcaKuranSonSayfa = 'arapca_kuran_son_sayfa';

  static Future<int> loadKuranSayfa() async {
    final prefs = await _getPrefs();
    return _guvenliInt(prefs, 'kuran_son_sayfa') ?? 0;
  }

  static Future<void> saveKuranSayfa(int sayfa) async {
    final prefs = await _getPrefs();
    await prefs.setInt('kuran_son_sayfa', sayfa);
  }

  static Future<int> loadIngilizceKuranSayfa() async {
    final prefs = await _getPrefs();
    return _guvenliInt(prefs, _kIngilizceKuranSonSayfa) ?? 0;
  }

  static Future<void> saveIngilizceKuranSayfa(int sayfa) async {
    final prefs = await _getPrefs();
    await prefs.setInt(_kIngilizceKuranSonSayfa, sayfa);
  }

  static Future<int> loadArapcaKuranSayfa() async {
    final prefs = await _getPrefs();
    return _guvenliInt(prefs, _kArapcaKuranSonSayfa) ?? 0;
  }

  static Future<void> saveArapcaKuranSayfa(int sayfa) async {
    final prefs = await _getPrefs();
    await prefs.setInt(_kArapcaKuranSonSayfa, sayfa);
  }

  static String gunAnahtari(DateTime gun) {
    final ay = gun.month.toString().padLeft(2, '0');
    final g = gun.day.toString().padLeft(2, '0');
    return '${gun.year}-$ay-$g';
  }

  static int toplamZikir() {
    final prefs = _prefs;
    if (prefs == null) return 0;
    final kayitli = _guvenliInt(prefs, _kToplamZikir);
    if (kayitli != null) return kayitli;
    final mevcut = _guvenliInt(prefs, 'Zikir Sayisi') ?? 0;
    return mevcut;
  }

  static Future<void> saveToplamZikir(int toplam) {
    return _siradaYaz(() async {
      final prefs = await _getPrefs();
      await prefs.setInt(_kToplamZikir, toplam < 0 ? 0 : toplam);
    });
  }

  static Set<int> kapaliVakitlerSync() {
    final prefs = _prefs;
    if (prefs == null) return <int>{};
    final ham = _guvenliStringList(prefs, _kKapaliVakitler);
    if (ham == null || ham.isEmpty) return <int>{};
    final sonuc = <int>{};
    for (final oge in ham) {
      final i = int.tryParse(oge);
      if (i != null && i >= 0 && i < 6) sonuc.add(i);
    }
    return sonuc;
  }

  static Future<void> saveKapaliVakitler(Set<int> kapali) async {
    final liste = [
      for (final i in Set<int>.of(kapali))
        if (i >= 0 && i < 6) i,
    ]..sort();
    final prefs = await _getPrefs();
    await prefs.setStringList(
      _kKapaliVakitler,
      [for (final e in liste) '$e'],
    );
  }

  static bool sessizSaatlerAcik() {
    final prefs = _prefs;
    if (prefs == null) return false;
    return _guvenliBool(prefs, _kSessizSaatler) ?? false;
  }

  static Future<void> saveSessizSaatler(bool acik) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_kSessizSaatler, acik);
  }

  static int sessizBaslangicDakika() {
    final prefs = _prefs;
    if (prefs == null) return varsayilanSessizBaslangic;
    return (_guvenliInt(prefs, _kSessizBaslangic) ?? varsayilanSessizBaslangic)
        .clamp(0, 1439);
  }

  static int sessizBitisDakika() {
    final prefs = _prefs;
    if (prefs == null) return varsayilanSessizBitis;
    return (_guvenliInt(prefs, _kSessizBitis) ?? varsayilanSessizBitis)
        .clamp(0, 1439);
  }

  static Future<void> saveSessizAraligi(int baslangic, int bitis) async {
    final prefs = await _getPrefs();
    await prefs.setInt(_kSessizBaslangic, baslangic.clamp(0, 1439));
    await prefs.setInt(_kSessizBitis, bitis.clamp(0, 1439));
  }

  static const String _kSehirTurkiyeKapali = 'sehir_turkiye_kapali';
  static const String _kSehirSonUlke = 'sehir_son_ulke';
  static const String _kSehirSonUlkeAcik = 'sehir_son_ulke_acik';

  static String? sehirSonUlke() {
    final prefs = _prefs;
    if (prefs == null) return null;
    return _guvenliString(prefs, _kSehirSonUlke);
  }

  static Future<void> saveSehirSonUlke(String? ulke) async {
    final prefs = await _getPrefs();
    if (ulke == null || ulke.isEmpty) {
      await prefs.remove(_kSehirSonUlke);
    } else {
      await prefs.setString(_kSehirSonUlke, ulke);
    }
  }

  static bool flag(String anahtar, {bool varsayilan = false}) {
    final prefs = _prefs;
    if (prefs == null) return varsayilan;
    return _guvenliBool(prefs, anahtar) ?? varsayilan;
  }

  static Future<void> setFlag(String anahtar, bool deger) async {
    final prefs = await _getPrefs();
    await prefs.setBool(anahtar, deger);
  }

  static const String _kTitrexim = 'zikir_titrexim';
  static const String _kTikSesi = 'zikir_tik_sesi';
  static const String _kEkranAcik = 'zikir_ekran_acik';

  static bool titreximAcik() {
    final prefs = _prefs;
    if (prefs == null) return true;
    return _guvenliBool(prefs, _kTitrexim) ?? true;
  }

  static Future<void> saveTitreximAcik(bool acik) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_kTitrexim, acik);
  }

  static const String _kTitresimSiddeti = 'zikir_titresim_siddeti';

  static const String _kSifirlamaOnayi = 'zikir_sifirlama_onayi';

  static bool sifirlamaOnayi() {
    final prefs = _prefs;
    if (prefs == null) return true;
    return _guvenliBool(prefs, _kSifirlamaOnayi) ?? true;
  }

  static Future<void> saveSifirlamaOnayi(bool onayla) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_kSifirlamaOnayi, onayla);
  }

  static const String _kSaat24 = 'gorunum_saat_24';
  static const String _kGeriSayimSaniye = 'gorunum_geri_sayim_saniye';
  static const String _kArkaPlanKabe = 'gorunum_arka_plan_kabe';
  static const String _kKerahatGizle = 'gorunum_kerahat_gizle';
  static const String _kYaziOlcegi = 'gorunum_yazi_olcegi';
  static const String _kAnimasyonAzalt = 'gorunum_animasyon_azalt';
  static const String _kGununDuasiKart = 'gorunum_gunun_duasi_kart';

  @visibleForTesting
  static bool kerahatGizle() {
    final prefs = _prefs;
    if (prefs == null) return false;
    return _guvenliBool(prefs, _kKerahatGizle) ?? false;
  }

  static const String _kTemaRengi = 'tema_rengi';
  static const String _kYaziTipi = 'yazi_tipi';

  static final ValueNotifier<String> temaRengiNotifier =
      ValueNotifier<String>(AppColors.varsayilanTemaRengi);

  static String temaRengi() {
    final prefs = _prefs;
    final secim = prefs == null ? null : _guvenliString(prefs, _kTemaRengi);
    if (secim != null && AppColors.temaRenkleri.containsKey(secim)) {
      return secim;
    }
    return AppColors.varsayilanTemaRengi;
  }

  static Future<void> saveTemaRengi(String anahtar) async {
    final temiz = AppColors.temaRenkleri.containsKey(anahtar)
        ? anahtar
        : AppColors.varsayilanTemaRengi;
    final prefs = await _getPrefs();
    final kaydedildi = await prefs.setString(_kTemaRengi, temiz);
    if (!kaydedildi) return;
    AppColors.temaRengiUygula(temiz);
    temaRengiNotifier.value = temiz;
  }

  static const String _kGizliBolumler = 'gizli_bolumler';

  static const List<String> anaEkranBolumleri = [
    'vakit_karti',
    'vakit_seridi',
    'kerahat_ozeti',
  ];
  static const Set<String> _anaEkranBolumSet = {
    'vakit_karti',
    'vakit_seridi',
    'kerahat_ozeti',
  };

  @visibleForTesting
  static Set<String> gizliBolumler() {
    final prefs = _prefs;
    if (prefs == null) return const <String>{};
    final ham = _guvenliStringList(prefs, _kGizliBolumler);
    if (ham == null) {
      final kerahatGizli = _guvenliBool(prefs, _kKerahatGizle) ?? false;
      if (!kerahatGizli) return const <String>{};
      return {'kerahat_ozeti'};
    }
    if (ham.isEmpty) return const <String>{};
    return {
      for (final oge in ham)
        if (_anaEkranBolumSet.contains(oge)) oge,
    };
  }

  @visibleForTesting
  static Future<void> saveGizliBolumler(Iterable<String> bolumler) async {
    final prefs = await _getPrefs();
    final gizli = bolumler is Set<String> ? bolumler : bolumler.toSet();
    final temiz = [
      for (final oge in anaEkranBolumleri)
        if (gizli.contains(oge)) oge,
    ];
    await prefs.setStringList(_kGizliBolumler, temiz);
    await prefs.setBool(_kKerahatGizle, gizli.contains('kerahat_ozeti'));
  }

  static const String zikirHalkasiBolumu = 'zikir_halkasi';
  static const String _kBolumSirasi = 'ana_ekran_bolum_sirasi';

  static const List<String> varsayilanBolumSirasi = [
    'vakit_karti',
    'vakit_seridi',
    'kerahat_ozeti',
    zikirHalkasiBolumu,
  ];
  static const Set<String> _varsayilanBolumSirasiSet = {
    'vakit_karti',
    'vakit_seridi',
    'kerahat_ozeti',
    zikirHalkasiBolumu,
  };

  static List<String> _bolumSirasiTemizle(Iterable<String> ham) {
    final gorulen = <String>{};
    final temiz = <String>[
      for (final oge in ham)
        if (_varsayilanBolumSirasiSet.contains(oge) && gorulen.add(oge)) oge,
    ];
    for (final varsayilan in varsayilanBolumSirasi) {
      if (gorulen.add(varsayilan)) {
        temiz.add(varsayilan);
      }
    }
    return temiz;
  }

  @visibleForTesting
  static List<String> bolumSirasi() {
    final prefs = _prefs;
    if (prefs == null) return List<String>.from(varsayilanBolumSirasi);
    final ham = _guvenliStringList(prefs, _kBolumSirasi);
    if (ham == null) return List<String>.from(varsayilanBolumSirasi);
    return _bolumSirasiTemizle(ham);
  }

  @visibleForTesting
  static Future<void> saveBolumSirasi(List<String> sira) async {
    final prefs = await _getPrefs();
    final temiz = _bolumSirasiTemizle(sira);
    await prefs.setStringList(_kBolumSirasi, temiz);
  }

  static const String _kHizliErisim = 'ana_ekran_hizli_erisim';

  static const String _kKuranDevam = 'kuran_devam';
  static const String _kHicriKaydirma = 'hicri_kaydirma';

  static int hicriKaydirma() {
    final prefs = _prefs;
    if (prefs == null) return 0;
    return _guvenliInt(prefs, _kHicriKaydirma) ?? 0;
  }

  @visibleForTesting
  static Future<void> saveHicriKaydirma(int gun) async {
    final prefs = await _getPrefs();
    await prefs.setInt(_kHicriKaydirma, gun.clamp(-2, 2));
  }

  static const String _kResmiHicri = 'resmi_hicri_tarih';

  static final RegExp _isoTarihRegex = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  static DateTime? _isoTarihCoz(String iso) {
    final eslesme = _isoTarihRegex.firstMatch(iso);
    if (eslesme == null) return null;
    final y = int.parse(eslesme.group(1)!);
    final m = int.parse(eslesme.group(2)!);
    final d = int.parse(eslesme.group(3)!);
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    final tarih = DateTime.utc(y, m, d);
    if (tarih.year != y || tarih.month != m || tarih.day != d) {
      return null;
    }
    return tarih;
  }

  static bool _gecerliIsoTarihi(String iso) => _isoTarihCoz(iso) != null;

  static ({String iso, int gun, int ay, int yil, String? sehir})?
  resmiHicri() {
    final prefs = _prefs;
    if (prefs == null) return null;
    final ham = _guvenliString(prefs, _kResmiHicri);
    if (ham == null || ham.isEmpty) return null;
    final parca = ham.split('|');
    if ((parca.length != 4 && parca.length != 5) ||
        !_gecerliIsoTarihi(parca[0])) {
      return null;
    }
    final gun = int.tryParse(parca[1]);
    final ay = int.tryParse(parca[2]);
    final yil = int.tryParse(parca[3]);
    if (!_gecerliHicriParcasi(gun, ay, yil)) return null;
    final sehirHam = parca.length == 5 ? parca[4].trim() : '';
    return (
      iso: parca[0],
      gun: gun!,
      ay: ay!,
      yil: yil!,
      sehir: sehirHam.isEmpty ? null : sehirHam,
    );
  }

  static Future<void> saveResmiHicri({
    required String iso,
    required int gun,
    required int ay,
    required int yil,
    String? sehir,
  }) async {
    if (!_gecerliIsoTarihi(iso) || !_gecerliHicriParcasi(gun, ay, yil)) return;
    final prefs = await _getPrefs();
    final temizSehir = sehir?.replaceAll('|', ' ').trim() ?? '';
    final deger = temizSehir.isEmpty
        ? '$iso|$gun|$ay|$yil'
        : '$iso|$gun|$ay|$yil|$temizSehir';
    await prefs.setString(_kResmiHicri, deger);
  }

  static bool _gecerliHicriParcasi(int? gun, int? ay, int? yil) {
    if (gun == null || ay == null || yil == null) return false;
    return gun >= 1 &&
        gun <= 30 &&
        ay >= 1 &&
        ay <= 12 &&
        yil >= 1300 &&
        yil <= 1600;
  }

  static const String _kVakitHatirlatma = 'vakit_hatirlatma_dk';
  static const String _kHesaplamaYontemi = 'hesaplama_yontemi';
  static const String _kMezhep = 'hesaplama_mezhep';
  static const String _kYuksekEnlem = 'hesaplama_yuksek_enlem';
  static const String _kBugunSessiz = 'bugun_sessiz_vakitler';

  static int vakitHatirlatmaDakika() {
    final prefs = _prefs;
    if (prefs == null) return 10;
    return (_guvenliInt(prefs, _kVakitHatirlatma) ?? 10).clamp(0, 120);
  }

  static Future<void> saveVakitHatirlatmaDakika(int dakika) async {
    final prefs = await _getPrefs();
    await prefs.setInt(_kVakitHatirlatma, dakika.clamp(0, 120));
  }

  static int hesaplamaYontemi() {
    final prefs = _prefs;
    if (prefs == null) return 13;
    return _guvenliInt(prefs, _kHesaplamaYontemi) ?? 13;
  }

  @visibleForTesting
  static Future<void> saveHesaplamaYontemi(int yontem) async {
    final prefs = await _getPrefs();
    await prefs.setInt(_kHesaplamaYontemi, yontem);
  }

  static int mezhep() {
    final prefs = _prefs;
    if (prefs == null) return 1;
    return _guvenliInt(prefs, _kMezhep) ?? 1;
  }

  @visibleForTesting
  static Future<void> saveMezhep(int mezhep) async {
    final prefs = await _getPrefs();
    await prefs.setInt(_kMezhep, mezhep);
  }

  static int yuksekEnlem() {
    final prefs = _prefs;
    if (prefs == null) return 0;
    return _guvenliInt(prefs, _kYuksekEnlem) ?? 0;
  }

  static Set<int> bugunSessizVakitler({String? gunIso}) {
    final prefs = _prefs;
    if (prefs == null) return <int>{};
    final ham = _guvenliStringList(prefs, _kBugunSessiz);
    if (ham == null || ham.isEmpty) return <int>{};
    final bugun = (gunIso != null && gunIso.isNotEmpty)
        ? gunIso
        : gunAnahtari(DateTime.now());
    final sonuc = <int>{};
    for (final kayit in ham) {
      final parca = kayit.split(':');
      if (parca.length != 2 || parca[0] != bugun) continue;
      final index = int.tryParse(parca[1]);
      if (index != null && index >= 0 && index < 6) sonuc.add(index);
    }
    return sonuc;
  }

  static Future<void> vakitSessizeAl(int index, {String? gunIso}) {
    if (index < 0 || index >= 6) return Future<void>.value();
    return _siradaYaz(() async {
      final prefs = await _getPrefs();
      final hedef = (gunIso != null && gunIso.isNotEmpty)
          ? gunIso
          : gunAnahtari(DateTime.now());
      final hedefTarih = _isoTarihCoz(hedef);
      final altSinirIso = hedefTarih == null
          ? hedef
          : gunAnahtari(
              DateTime.utc(
                hedefTarih.year,
                hedefTarih.month,
                hedefTarih.day - 1,
              ),
            );
      final kayitlar = <String>{};
      final mevcutListe = _guvenliStringList(prefs, _kBugunSessiz) ?? const [];
      for (final kayit in mevcutListe) {
        final parca = kayit.split(':');
        if (parca.length != 2) continue;
        final tarih = parca[0];
        final vakit = int.tryParse(parca[1]);
        if (vakit == null || vakit < 0 || vakit >= 6) continue;
        if (!_gecerliIsoTarihi(tarih)) continue;
        if (tarih.compareTo(altSinirIso) < 0) continue;
        kayitlar.add('$tarih:$vakit');
      }
      kayitlar.add('$hedef:$index');
      await prefs.setStringList(
        _kBugunSessiz,
        kayitlar.toList()..sort(),
      );
    });
  }

  static const String _kVakitHatirlatmalari = 'vakit_hatirlatmalari';
  static const String _kEzanSesModu = 'ezan_ses_modu';
  static const String _kCumaBildirimi = 'cuma_bildirimi';
  static const String _kGununDuasiBildirim = 'gunun_duasi_bildirim';
  static const String _kGununDuasiSaat = 'gunun_duasi_saat';

  static Map<int, int> vakitHatirlatmalariSync() {
    final prefs = _prefs;
    if (prefs == null) return <int, int>{};
    final ham = _guvenliStringList(prefs, _kVakitHatirlatmalari);
    if (ham == null || ham.isEmpty) return <int, int>{};
    final sonuc = <int, int>{};
    for (final kayit in ham) {
      final parca = kayit.split(':');
      if (parca.length != 2) continue;
      final index = int.tryParse(parca[0]);
      final dakika = int.tryParse(parca[1]);
      if (index == null || dakika == null) continue;
      if (index < 0 || index >= 6) continue;
      sonuc[index] = dakika.clamp(0, 120);
    }
    return sonuc;
  }

  static Future<void> _vakitHatirlatmalariniYaz(
    Map<int, int> degerler,
  ) async {
    final prefs = await _getPrefs();
    final kayitlar = [
      for (final e in degerler.entries)
        if (e.key >= 0 && e.key < 6) '${e.key}:${e.value.clamp(0, 120)}',
    ]..sort();
    await prefs.setStringList(_kVakitHatirlatmalari, kayitlar);
  }

  @visibleForTesting
  static Future<void> saveVakitHatirlatmalari(Map<int, int> degerler) =>
      _siradaYaz(() => _vakitHatirlatmalariniYaz(degerler));

  static int vakitHatirlatmaDakikaFor(int index) {
    final prefs = _prefs;
    if (prefs == null || index < 0 || index >= 6) {
      return vakitHatirlatmaDakika();
    }
    final ham = _guvenliStringList(prefs, _kVakitHatirlatmalari);
    if (ham == null || ham.isEmpty) return vakitHatirlatmaDakika();
    for (final kayit in ham) {
      final parca = kayit.split(':');
      if (parca.length != 2) continue;
      if (int.tryParse(parca[0]) == index) {
        final dakika = int.tryParse(parca[1]);
        if (dakika != null) return dakika.clamp(0, 120);
      }
    }
    return vakitHatirlatmaDakika();
  }

  @visibleForTesting
  static Future<void> saveVakitHatirlatmaFor(int index, int dakika) {
    if (index < 0 || index >= 6) return Future<void>.value();
    return _siradaYaz(() async {
      await _getPrefs();
      final degerler = vakitHatirlatmalariSync();
      degerler[index] = dakika.clamp(0, 120);
      await _vakitHatirlatmalariniYaz(degerler);
    });
  }

  static Future<void> vakitHatirlatmalariniTemizle() {
    return _siradaYaz(() async {
      final prefs = await _getPrefs();
      await prefs.remove(_kVakitHatirlatmalari);
    });
  }

  static bool cumaBildirimi() {
    final prefs = _prefs;
    if (prefs == null) return true;
    return _guvenliBool(prefs, _kCumaBildirimi) ?? true;
  }

  @visibleForTesting
  static Future<void> saveCumaBildirimi(bool acik) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_kCumaBildirimi, acik);
  }

  static const String _kKuranYerImleri = 'kuran_yer_imleri';
  static const String _kIngilizceKuranYerImleri = 'ingilizce_kuran_yer_imleri';
  static const String _kArapcaKuranYerImleri = 'arapca_kuran_yer_imleri';

  static List<int> _yerImleriSyncAnahtarla(String anahtar) {
    final prefs = _prefs;
    if (prefs == null) return <int>[];
    final ham = _guvenliStringList(prefs, anahtar);
    if (ham == null || ham.isEmpty) return <int>[];
    final benzersiz = <int>{};
    for (final s in ham) {
      final deger = int.tryParse(s);
      if (deger != null) benzersiz.add(deger);
    }
    return benzersiz.toList()..sort();
  }

  static Future<void> _saveYerImleriAnahtarla(
    String anahtar,
    List<int> sayfalar,
  ) async {
    final prefs = await _getPrefs();
    final temiz = sayfalar.toSet().toList()..sort();
    await prefs.setStringList(
      anahtar,
      [for (final e in temiz) '$e'],
    );
  }

  static Future<bool> _yerImiDegistirAnahtarla(
    String anahtar,
    int sayfa,
  ) {
    return _siradaYaz(() async {
      await _getPrefs();
      final liste = _yerImleriSyncAnahtarla(anahtar);
      final vardi = liste.remove(sayfa);
      if (!vardi) liste.add(sayfa);
      await _saveYerImleriAnahtarla(anahtar, liste);
      return !vardi;
    });
  }

  static List<int> kuranYerImleriSync() =>
      _yerImleriSyncAnahtarla(_kKuranYerImleri);

  static Future<void> saveKuranYerImleri(List<int> sayfalar) =>
      _siradaYaz(() => _saveYerImleriAnahtarla(_kKuranYerImleri, sayfalar));

  static Future<bool> kuranYerImiDegistir(int sayfa) =>
      _yerImiDegistirAnahtarla(_kKuranYerImleri, sayfa);

  static List<int> ingilizceKuranYerImleriSync() =>
      _yerImleriSyncAnahtarla(_kIngilizceKuranYerImleri);

  static Future<void> saveIngilizceKuranYerImleri(List<int> sayfalar) =>
      _siradaYaz(
        () => _saveYerImleriAnahtarla(_kIngilizceKuranYerImleri, sayfalar),
      );

  static Future<bool> ingilizceKuranYerImiDegistir(int sayfa) =>
      _yerImiDegistirAnahtarla(_kIngilizceKuranYerImleri, sayfa);

  static List<int> arapcaKuranYerImleriSync() =>
      _yerImleriSyncAnahtarla(_kArapcaKuranYerImleri);

  static Future<void> saveArapcaKuranYerImleri(List<int> sayfalar) =>
      _siradaYaz(
        () => _saveYerImleriAnahtarla(_kArapcaKuranYerImleri, sayfalar),
      );

  static Future<bool> arapcaKuranYerImiDegistir(int sayfa) =>
      _yerImiDegistirAnahtarla(_kArapcaKuranYerImleri, sayfa);

  static const String _kRamazanModu = 'ramazan_modu';
  static const String _kSahurAlarmi = 'ramazan_sahur_alarmi';
  static const String _kOrucGunleri = 'ramazan_oruc_gunleri';

  static bool ramazanModu() {
    final prefs = _prefs;
    if (prefs == null) return false;
    return _guvenliBool(prefs, _kRamazanModu) ?? false;
  }

  static Future<void> saveRamazanModu(bool acik) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_kRamazanModu, acik);
  }

  static bool sahurAlarmi() {
    final prefs = _prefs;
    if (prefs == null) return false;
    return _guvenliBool(prefs, _kSahurAlarmi) ?? false;
  }

  static Future<void> saveSahurAlarmi(bool acik) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_kSahurAlarmi, acik);
  }

  static Set<String> orucGunleriSync() {
    final prefs = _prefs;
    if (prefs == null) return <String>{};
    final ham = _guvenliStringList(prefs, _kOrucGunleri);
    if (ham == null || ham.isEmpty) return <String>{};
    return {
      for (final e in ham)
        if (e.isNotEmpty) e,
    };
  }

  static Future<void> orucDurumuDegistir(DateTime gun) {
    return _siradaYaz(() async {
      final prefs = await _getPrefs();
      final anahtar = gunAnahtari(gun);
      final gunler = orucGunleriSync();
      if (!gunler.remove(anahtar)) gunler.add(anahtar);
      await prefs.setStringList(_kOrucGunleri, gunler.toList()..sort());
    });
  }
}
