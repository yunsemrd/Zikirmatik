part of '../storage_service.dart';

const String _kSehirTurkiyeKapali = 'sehir_turkiye_kapali';
const String _kSehirSonUlke = 'sehir_son_ulke';
const String _kSehirSonUlkeAcik = 'sehir_son_ulke_acik';
const String _kTitrexim = 'zikir_titrexim';
const String _kTikSesi = 'zikir_tik_sesi';
const String _kEkranAcik = 'zikir_ekran_acik';
const String _kTitresimSiddeti = 'zikir_titresim_siddeti';
const String _kSifirlamaOnayi = 'zikir_sifirlama_onayi';
const String _kSaat24 = 'gorunum_saat_24';
const String _kGeriSayimSaniye = 'gorunum_geri_sayim_saniye';
const String _kArkaPlanKabe = 'gorunum_arka_plan_kabe';
const String _kKerahatGizle = 'gorunum_kerahat_gizle';
const String _kYaziOlcegi = 'gorunum_yazi_olcegi';
const String _kAnimasyonAzalt = 'gorunum_animasyon_azalt';
const String _kGununDuasiKart = 'gorunum_gunun_duasi_kart';
const String _kTemaRengi = 'tema_rengi';
const String _kYaziTipi = 'yazi_tipi';
const String _kGizliBolumler = 'gizli_bolumler';
const String _kBolumSirasi = 'ana_ekran_bolum_sirasi';
const String _kHizliErisim = 'ana_ekran_hizli_erisim';
const String _kHesaplamaYontemi = 'hesaplama_yontemi';
const String _kMezhep = 'hesaplama_mezhep';
const String _kYuksekEnlem = 'hesaplama_yuksek_enlem';

const Set<String> _anaEkranBolumSet = {
  'vakit_karti',
  'vakit_seridi',
  'kerahat_ozeti',
};

const Set<String> _varsayilanBolumSirasiSet = {
  'vakit_karti',
  'vakit_seridi',
  'kerahat_ozeti',
  StorageService.zikirHalkasiBolumu,
};

Future<void> _saveCity(String city) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setString('secili sehir', city);
}

Future<void> _saveLanguage(String languageCode) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setString('uygulama_dili', languageCode);
}

String? _sehirSonUlke() => StorageService._prefs?.getString(_kSehirSonUlke);

Future<void> _saveSehirSonUlke(String? ulke) async {
  final prefs = await StorageService._getPrefs();
  if (ulke == null || ulke.isEmpty) {
    await prefs.remove(_kSehirSonUlke);
  } else {
    await prefs.setString(_kSehirSonUlke, ulke);
  }
}

bool _flag(String anahtar, {bool varsayilan = false}) =>
    StorageService._prefs?.getBool(anahtar) ?? varsayilan;

Future<void> _setFlag(String anahtar, bool deger) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setBool(anahtar, deger);
}

bool _titreximAcik() => StorageService._prefs?.getBool(_kTitrexim) ?? true;

Future<void> _saveTitreximAcik(bool acik) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setBool(_kTitrexim, acik);
}

bool _sifirlamaOnayi() =>
    StorageService._prefs?.getBool(_kSifirlamaOnayi) ?? true;

Future<void> _saveSifirlamaOnayi(bool onayla) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setBool(_kSifirlamaOnayi, onayla);
}

bool _kerahatGizle() =>
    StorageService._prefs?.getBool(_kKerahatGizle) ?? false;

String _temaRengi() {
  final secim = StorageService._prefs?.getString(_kTemaRengi);
  if (secim != null && AppColors.temaRenkleri.containsKey(secim)) {
    return secim;
  }
  return AppColors.varsayilanTemaRengi;
}

Future<void> _saveTemaRengi(String anahtar) async {
  final temiz = AppColors.temaRenkleri.containsKey(anahtar)
      ? anahtar
      : AppColors.varsayilanTemaRengi;
  final prefs = await StorageService._getPrefs();
  final kaydedildi = await prefs.setString(_kTemaRengi, temiz);
  if (!kaydedildi) return;
  AppColors.temaRengiUygula(temiz);
  StorageService.temaRengiNotifier.value = temiz;
}

Set<String> _gizliBolumler() {
  final prefs = StorageService._prefs;
  final ham = prefs?.getStringList(_kGizliBolumler);
  if (ham == null) {
    final kerahatGizli = prefs?.getBool(_kKerahatGizle) ?? false;
    if (!kerahatGizli) return const <String>{};
    return {'kerahat_ozeti'};
  }
  if (ham.isEmpty) return const <String>{};
  return {
    for (final oge in ham)
      if (_anaEkranBolumSet.contains(oge)) oge,
  };
}

Future<void> _saveGizliBolumler(Iterable<String> bolumler) async {
  final prefs = await StorageService._getPrefs();
  final gizli = bolumler is Set<String> ? bolumler : bolumler.toSet();
  final temiz = [
    for (final oge in StorageService.anaEkranBolumleri)
      if (gizli.contains(oge)) oge,
  ];
  await prefs.setStringList(_kGizliBolumler, temiz);
  await prefs.setBool(_kKerahatGizle, gizli.contains('kerahat_ozeti'));
}

List<String> _bolumSirasiTemizle(Iterable<String> ham) {
  final gorulen = <String>{};
  final temiz = <String>[
    for (final oge in ham)
      if (_varsayilanBolumSirasiSet.contains(oge) && gorulen.add(oge)) oge,
  ];
  for (final varsayilan in StorageService.varsayilanBolumSirasi) {
    if (gorulen.add(varsayilan)) {
      temiz.add(varsayilan);
    }
  }
  return temiz;
}

List<String> _bolumSirasi() {
  final ham = StorageService._prefs?.getStringList(_kBolumSirasi);
  if (ham == null) {
    return List<String>.from(StorageService.varsayilanBolumSirasi);
  }
  return _bolumSirasiTemizle(ham);
}

Future<void> _saveBolumSirasi(List<String> sira) async {
  final prefs = await StorageService._getPrefs();
  final temiz = _bolumSirasiTemizle(sira);
  await prefs.setStringList(_kBolumSirasi, temiz);
}

int _hesaplamaYontemi() =>
    StorageService._prefs?.getInt(_kHesaplamaYontemi) ?? 13;

Future<void> _saveHesaplamaYontemi(int yontem) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setInt(_kHesaplamaYontemi, yontem);
}

int _mezhep() => StorageService._prefs?.getInt(_kMezhep) ?? 1;

Future<void> _saveMezhep(int mezhep) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setInt(_kMezhep, mezhep);
}

int _yuksekEnlem() => StorageService._prefs?.getInt(_kYuksekEnlem) ?? 0;
