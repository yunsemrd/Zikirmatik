import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme/app_theme.dart';

part 'storage/migrasyon_depolama.dart';
part 'storage/zikir_depolama.dart';
part 'storage/ayar_depolama.dart';
part 'storage/bildirim_depolama.dart';
part 'storage/kuran_depolama.dart';
part 'storage/ramazan_hicri_depolama.dart';

class StorageService {
  static SharedPreferences? _prefs;
  static Future<void>? _initFuture;
  static bool _initTamamlandi = false;
  static Future<void>? _aktifZikirYazma;
  static Future<void>? _depolamaYazmaSirasi;

  static const int varsayilanSessizBaslangic = 23 * 60;
  static const int varsayilanSessizBitis = 6 * 60;
  static const String varsayilanSehir = '__varsayilan_sehir__';
  static const Duration tesbihatDevamSuresi = Duration(minutes: 30);

  static final ValueNotifier<String> temaRengiNotifier =
      ValueNotifier<String>(AppColors.varsayilanTemaRengi);

  static const List<String> anaEkranBolumleri = [
    'vakit_karti',
    'vakit_seridi',
    'kerahat_ozeti',
  ];

  static const String zikirHalkasiBolumu = 'zikir_halkasi';

  static const List<String> varsayilanBolumSirasi = [
    'vakit_karti',
    'vakit_seridi',
    'kerahat_ozeti',
    zikirHalkasiBolumu,
  ];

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

  static Future<void> reload() async {
    if (_prefs == null) {
      await init();
      return;
    }
    await _prefs!.reload();
    await _ayarSadelestirmeMigrasyonuUygula(_prefs!);
    _gorunumNotifierlariGuncelle();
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
    _aktifZikirYazma = null;
    _depolamaYazmaSirasi = null;
    _gorunumNotifierlariGuncelle();
  }

  static Future<SharedPreferences> _getPrefs() async {
    await init();
    return _prefs!;
  }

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

  static Future<void> _zikirSiradaYaz(Future<void> Function() islem) async {
    while (_aktifZikirYazma != null) {
      try {
        await _aktifZikirYazma;
      } catch (_) {}
    }
    final gorev = islem();
    _aktifZikirYazma = gorev;
    try {
      await gorev;
    } finally {
      if (identical(_aktifZikirYazma, gorev)) {
        _aktifZikirYazma = null;
      }
    }
  }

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
      'counter': prefs.getInt('Zikir Sayisi') ?? 0,
      'zikir': prefs.getString('zikir tipi') ?? "subhanallah",
      'city': prefs.getString('secili sehir') ?? varsayilanSehir,
      'language': prefs.getString('uygulama_dili'),
    };
  }

  static Future<Map<String, dynamic>> loadAll() async {
    await init();
    return loadAllSync();
  }

  static String gunAnahtari(DateTime gun) {
    final ay = gun.month.toString().padLeft(2, '0');
    final g = gun.day.toString().padLeft(2, '0');
    return '${gun.year}-$ay-$g';
  }

  static Map<String, int> zikirSayaclariSync() => _zikirSayaclariSync();

  static int zikirSayaciFor(String zikir) => _zikirSayaciFor(zikir);

  static Future<void> saveZikirSayaci(String zikir, int counter) =>
      _saveZikirSayaci(zikir, counter);

  static Future<void> saveZikirDurumu({
    required String aktifZikir,
    required Map<String, int> sayaclar,
    int? toplamZikir,
  }) =>
      _saveZikirDurumu(
        aktifZikir: aktifZikir,
        sayaclar: sayaclar,
        toplamZikir: toplamZikir,
      );

  static Future<void> saveCounter(int counter) => _saveCounter(counter);

  static ({int adimIndex, List<int> sayaclar, int zamanMs})?
      tesbihatDurumuSync({DateTime? simdi, int adimSayisi = 7}) =>
          _tesbihatDurumuSync(simdi: simdi, adimSayisi: adimSayisi);

  static Future<void> saveTesbihatDurumu({
    required int adimIndex,
    required List<int> sayaclar,
    DateTime? simdi,
  }) =>
      _saveTesbihatDurumu(
        adimIndex: adimIndex,
        sayaclar: sayaclar,
        simdi: simdi,
      );

  static Future<void> clearTesbihatDurumu() => _clearTesbihatDurumu();

  static Future<void> saveZikir(String zikir) => _saveZikir(zikir);

  static int toplamZikir() => _toplamZikir();

  static Future<void> saveToplamZikir(int toplam) => _saveToplamZikir(toplam);

  static Future<void> saveCity(String city) => _saveCity(city);

  static Future<void> saveLanguage(String languageCode) =>
      _saveLanguage(languageCode);

  static Future<int> loadKuranSayfa() => _loadKuranSayfa();

  static Future<void> saveKuranSayfa(int sayfa) => _saveKuranSayfa(sayfa);

  static Future<int> loadIngilizceKuranSayfa() => _loadIngilizceKuranSayfa();

  static Future<void> saveIngilizceKuranSayfa(int sayfa) =>
      _saveIngilizceKuranSayfa(sayfa);

  static Future<int> loadArapcaKuranSayfa() => _loadArapcaKuranSayfa();

  static Future<void> saveArapcaKuranSayfa(int sayfa) =>
      _saveArapcaKuranSayfa(sayfa);

  static Set<int> kapaliVakitlerSync() => _kapaliVakitlerSync();

  static Future<void> saveKapaliVakitler(Set<int> kapali) =>
      _saveKapaliVakitler(kapali);

  static bool sessizSaatlerAcik() => _sessizSaatlerAcik();

  static Future<void> saveSessizSaatler(bool acik) => _saveSessizSaatler(acik);

  static int sessizBaslangicDakika() => _sessizBaslangicDakika();

  static int sessizBitisDakika() => _sessizBitisDakika();

  static Future<void> saveSessizAraligi(int baslangic, int bitis) =>
      _saveSessizAraligi(baslangic, bitis);

  static String? sehirSonUlke() => _sehirSonUlke();

  static Future<void> saveSehirSonUlke(String? ulke) => _saveSehirSonUlke(ulke);

  static bool flag(String anahtar, {bool varsayilan = false}) =>
      _flag(anahtar, varsayilan: varsayilan);

  static Future<void> setFlag(String anahtar, bool deger) =>
      _setFlag(anahtar, deger);

  static bool titreximAcik() => _titreximAcik();

  static Future<void> saveTitreximAcik(bool acik) => _saveTitreximAcik(acik);

  static bool sifirlamaOnayi() => _sifirlamaOnayi();

  static Future<void> saveSifirlamaOnayi(bool onayla) =>
      _saveSifirlamaOnayi(onayla);

  static bool kerahatGizle() => _kerahatGizle();

  static String temaRengi() => _temaRengi();

  static Future<void> saveTemaRengi(String anahtar) => _saveTemaRengi(anahtar);

  static Set<String> gizliBolumler() => _gizliBolumler();

  static Future<void> saveGizliBolumler(Iterable<String> bolumler) =>
      _saveGizliBolumler(bolumler);

  static List<String> bolumSirasi() => _bolumSirasi();

  static Future<void> saveBolumSirasi(List<String> sira) =>
      _saveBolumSirasi(sira);

  static int hicriKaydirma() => _hicriKaydirma();

  static Future<void> saveHicriKaydirma(int gun) => _saveHicriKaydirma(gun);

  static ({String iso, int gun, int ay, int yil, String? sehir})?
      resmiHicri() => _resmiHicri();

  static Future<void> saveResmiHicri({
    required String iso,
    required int gun,
    required int ay,
    required int yil,
    String? sehir,
  }) =>
      _saveResmiHicri(iso: iso, gun: gun, ay: ay, yil: yil, sehir: sehir);

  static int vakitHatirlatmaDakika() => _vakitHatirlatmaDakika();

  static Future<void> saveVakitHatirlatmaDakika(int dakika) =>
      _saveVakitHatirlatmaDakika(dakika);

  static int hesaplamaYontemi() => _hesaplamaYontemi();

  static Future<void> saveHesaplamaYontemi(int yontem) =>
      _saveHesaplamaYontemi(yontem);

  static int mezhep() => _mezhep();

  static Future<void> saveMezhep(int mezhep) => _saveMezhep(mezhep);

  static int yuksekEnlem() => _yuksekEnlem();

  static Set<int> bugunSessizVakitler({String? gunIso}) =>
      _bugunSessizVakitler(gunIso: gunIso);

  static Future<void> vakitSessizeAl(int index, {String? gunIso}) =>
      _vakitSessizeAl(index, gunIso: gunIso);

  static Map<int, int> vakitHatirlatmalariSync() =>
      _vakitHatirlatmalariSync();

  static Future<void> saveVakitHatirlatmalari(Map<int, int> degerler) =>
      _saveVakitHatirlatmalari(degerler);

  static int vakitHatirlatmaDakikaFor(int index) =>
      _vakitHatirlatmaDakikaFor(index);

  static Future<void> saveVakitHatirlatmaFor(int index, int dakika) =>
      _saveVakitHatirlatmaFor(index, dakika);

  static Future<void> vakitHatirlatmalariniTemizle() =>
      _vakitHatirlatmalariniTemizle();

  static bool cumaBildirimi() => _cumaBildirimi();

  static Future<void> saveCumaBildirimi(bool acik) => _saveCumaBildirimi(acik);

  static List<int> kuranYerImleriSync() => _kuranYerImleriSync();

  static Future<void> saveKuranYerImleri(List<int> sayfalar) =>
      _saveKuranYerImleri(sayfalar);

  static Future<bool> kuranYerImiDegistir(int sayfa) =>
      _kuranYerImiDegistir(sayfa);

  static List<int> ingilizceKuranYerImleriSync() =>
      _ingilizceKuranYerImleriSync();

  static Future<void> saveIngilizceKuranYerImleri(List<int> sayfalar) =>
      _saveIngilizceKuranYerImleri(sayfalar);

  static Future<bool> ingilizceKuranYerImiDegistir(int sayfa) =>
      _ingilizceKuranYerImiDegistir(sayfa);

  static List<int> arapcaKuranYerImleriSync() => _arapcaKuranYerImleriSync();

  static Future<void> saveArapcaKuranYerImleri(List<int> sayfalar) =>
      _saveArapcaKuranYerImleri(sayfalar);

  static Future<bool> arapcaKuranYerImiDegistir(int sayfa) =>
      _arapcaKuranYerImiDegistir(sayfa);

  static bool ramazanModu() => _ramazanModu();

  static Future<void> saveRamazanModu(bool acik) => _saveRamazanModu(acik);

  static bool sahurAlarmi() => _sahurAlarmi();

  static Future<void> saveSahurAlarmi(bool acik) => _saveSahurAlarmi(acik);

  static Set<String> orucGunleriSync() => _orucGunleriSync();

  static Future<void> orucDurumuDegistir(DateTime gun) =>
      _orucDurumuDegistir(gun);
}
