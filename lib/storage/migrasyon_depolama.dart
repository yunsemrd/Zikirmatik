part of '../storage_service.dart';

const String _kAyarSadelestirmeMigrasyon = 'ayar_sadelestirme_v1';
const String _kAyarSadelestirmeMigrasyonV2 = 'ayar_sadelestirme_v2';
const String _kAyarSadelestirmeMigrasyonV3 = 'ayar_sadelestirme_v3';
const String _kAyarSadelestirmeMigrasyonV4 = 'ayar_sadelestirme_v4';
const String _kAyarSadelestirmeMigrasyonV5 = 'ayar_sadelestirme_v5';
const String _kAyarSadelestirmeMigrasyonV6 = 'ayar_sadelestirme_v6';
const String _kAyarSadelestirmeMigrasyonV7 = 'ayar_sadelestirme_v7';

const List<String> _kaldirilanNisAnahtarlar = [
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

Future<void> _ayarSadelestirmeMigrasyonuUygula(
  SharedPreferences prefs,
) async {
  if (prefs.getBool(_kAyarSadelestirmeMigrasyon) != true) {
    final bildirimDegisti = prefs.containsKey(_kCumaBildirimi) ||
        prefs.containsKey(_kGununDuasiBildirim) ||
        prefs.containsKey(_kGununDuasiSaat) ||
        prefs.containsKey(_kVakitHatirlatmalari) ||
        prefs.containsKey(_kEzanSesModu) ||
        prefs.containsKey(_kHesaplamaYontemi) ||
        prefs.containsKey(_kMezhep) ||
        prefs.containsKey(_kYuksekEnlem) ||
        prefs.containsKey(_kHicriKaydirma);
    for (final anahtar in _kaldirilanNisAnahtarlar) {
      if (prefs.containsKey(anahtar)) {
        await prefs.remove(anahtar);
      }
    }
    if (bildirimDegisti) {
      await prefs.remove('son_bildirim_imzasi');
    }
    await prefs.setBool(_kAyarSadelestirmeMigrasyon, true);
    await prefs.setBool(_kAyarSadelestirmeMigrasyonV2, true);
    await prefs.setBool(_kAyarSadelestirmeMigrasyonV3, true);
    await prefs.setBool(_kAyarSadelestirmeMigrasyonV4, true);
    await prefs.setBool(_kAyarSadelestirmeMigrasyonV5, true);
    await prefs.setBool(_kAyarSadelestirmeMigrasyonV6, true);
    await prefs.setBool(_kAyarSadelestirmeMigrasyonV7, true);
  }
  if (prefs.getBool(_kAyarSadelestirmeMigrasyonV2) != true) {
    await prefs.remove(_kSaat24);
    await prefs.remove(_kTikSesi);
    await prefs.setBool(_kAyarSadelestirmeMigrasyonV2, true);
  }
  if (prefs.getBool(_kAyarSadelestirmeMigrasyonV3) != true) {
    final ezanDegisti = prefs.containsKey(_kEzanSesModu);
    await prefs.remove(_kYaziOlcegi);
    await prefs.remove(_kEkranAcik);
    await prefs.remove(_kEzanSesModu);
    if (ezanDegisti) {
      await prefs.remove('son_bildirim_imzasi');
    }
    await prefs.setBool(_kAyarSadelestirmeMigrasyonV3, true);
  }
  if (prefs.getBool(_kAyarSadelestirmeMigrasyonV4) != true) {
    await prefs.remove('hatim_okunan_cuzler');
    await prefs.remove('hatim_tamamlanan_sayi');
    await prefs.setBool(_kAyarSadelestirmeMigrasyonV4, true);
  }
  if (prefs.getBool(_kAyarSadelestirmeMigrasyonV5) != true) {
    final gununDuasiBildirimiVardi = prefs.containsKey(_kGununDuasiBildirim) ||
        prefs.containsKey(_kGununDuasiSaat);
    await prefs.remove('dua_favorileri');
    await prefs.remove('dua_son_okunanlar');
    await prefs.remove(_kGununDuasiKart);
    await prefs.remove(_kGununDuasiBildirim);
    await prefs.remove(_kGununDuasiSaat);
    if (gununDuasiBildirimiVardi) {
      await prefs.remove('son_bildirim_imzasi');
    }
    await prefs.setBool(_kAyarSadelestirmeMigrasyonV5, true);
  }
  if (prefs.getBool(_kAyarSadelestirmeMigrasyonV6) != true) {
    await prefs.remove(_kGizliBolumler);
    await prefs.remove(_kKerahatGizle);
    await prefs.remove(_kBolumSirasi);
    await prefs.setBool(_kAyarSadelestirmeMigrasyonV6, true);
  }
  if (prefs.getBool(_kAyarSadelestirmeMigrasyonV7) != true) {
    final vakitAyariDegisti = prefs.containsKey(_kHesaplamaYontemi) ||
        prefs.containsKey(_kMezhep) ||
        prefs.containsKey(_kYuksekEnlem) ||
        prefs.containsKey(_kHicriKaydirma);
    var tumSilindi = true;
    for (final anahtar in const [
      _kHesaplamaYontemi,
      _kMezhep,
      _kYuksekEnlem,
      _kHicriKaydirma,
    ]) {
      if (prefs.containsKey(anahtar) && !await prefs.remove(anahtar)) {
        tumSilindi = false;
      }
    }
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
