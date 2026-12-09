import 'dart:ui' show Locale, TextDirection;

import 'package:flutter/foundation.dart';
import 'storage_service.dart';
import 'translations.dart';

export 'translations.dart';

class LanguageManager {
  static final ValueNotifier<String> activeLanguage =
      ValueNotifier<String>("tr");

  static const String varsayilanSistemDili = 'en';

  static const Map<String, String> _eskiIsoDilKodlari = {
    'in': 'id',
  };

  static String get current => activeLanguage.value;

  static Future<void> setLanguage(String langCode) async {
    if (activeLanguage.value != langCode) {
      activeLanguage.value = langCode;
    }
    await StorageService.saveLanguage(langCode);
  }

  static void init(String langCode) {
    activeLanguage.value = langCode;
  }

  static String baslangicDiliBelirle({
    String? kayitliDil,
    Locale? sistemLocale,
    Iterable<Locale>? sistemLokalleri,
  }) {
    final temizKayitli = _dilKoduNormallestir(kayitliDil);
    if (temizKayitli != null && dunyaDilleriMap.containsKey(temizKayitli)) {
      return temizKayitli;
    }

    return sistemDiliCoz(
      sistemLocale: sistemLocale,
      sistemLokalleri: sistemLokalleri,
    );
  }

  static String sistemDiliCoz({
    Locale? sistemLocale,
    Iterable<Locale>? sistemLokalleri,
  }) {
    final birincil = _localeEslesmesi(sistemLocale);
    if (birincil != null) return birincil;

    if (sistemLokalleri != null) {
      for (final locale in sistemLokalleri) {
        final eslesen = _localeEslesmesi(locale);
        if (eslesen != null) return eslesen;
      }
    }

    return varsayilanSistemDili;
  }

  static bool sistemDiliniEsitle({
    String? kayitliDil,
    Locale? sistemLocale,
    Iterable<Locale>? sistemLokalleri,
  }) {
    final hedef = baslangicDiliBelirle(
      kayitliDil: kayitliDil,
      sistemLocale: sistemLocale,
      sistemLokalleri: sistemLokalleri,
    );
    if (activeLanguage.value == hedef) return false;
    activeLanguage.value = hedef;
    return true;
  }

  static String? _dilKoduNormallestir(String? kod) {
    if (kod == null) return null;
    final temiz = kod.trim().toLowerCase();
    if (temiz.isEmpty) return null;
    final ana = temiz.split(RegExp(r'[-_]')).first;
    if (ana.isEmpty || ana == 'und') return null;
    return _eskiIsoDilKodlari[ana] ?? ana;
  }

  static String? _localeEslesmesi(Locale? locale) {
    if (locale == null) return null;
    final norm = _dilKoduNormallestir(locale.languageCode);
    if (norm != null && dunyaDilleriMap.containsKey(norm)) {
      return norm;
    }
    return null;
  }
}

String get aktifDil => LanguageManager.current;
set aktifDil(String val) => LanguageManager.activeLanguage.value = val;

final Map<String, String> dunyaDilleriMap = {
  'tr': 'Türkçe',
  'en': 'English',
  'ar': 'العربية',
  'de': 'Deutsch',
  'fr': 'Français',
  'ru': 'Русский',
  'az': 'Azərbaycanca',
  'uz': 'Oʻzbekcha',
  'kk': 'Қазақ тілі',
  'fa': 'فارسی',
  'ur': 'اردو',
  'id': 'Bahasa Indonesia',
  'ms': 'Bahasa Melayu',
  'es': 'Español',
  'it': 'Italiano',
  'nl': 'Nederlands',
  'bs': 'Bosanski',
  'sq': 'Shqip',
};

String ceviri(String anahtar) {
  return dilSozlugu[LanguageManager.current]?[anahtar] ??
      dilSozlugu['en']?[anahtar] ??
      dilSozlugu['tr']?[anahtar] ??
      anahtar;
}

bool get aktifDilSagdanSola =>
    const {'ar', 'fa', 'ur'}.contains(LanguageManager.current);

TextDirection get metinYonu =>
    aktifDilSagdanSola ? TextDirection.rtl : TextDirection.ltr;

String batiRakamlari(String metin) {
  var donusumGerekli = false;
  final len = metin.length;
  for (var i = 0; i < len; i++) {
    final c = metin.codeUnitAt(i);
    if ((c >= 0x0660 && c <= 0x0669) || (c >= 0x06F0 && c <= 0x06F9)) {
      donusumGerekli = true;
      break;
    }
  }
  if (!donusumGerekli) return metin;

  final buffer = StringBuffer();
  for (final code in metin.runes) {
    if (code >= 0x0660 && code <= 0x0669) {
      buffer.writeCharCode(0x30 + (code - 0x0660));
    } else if (code >= 0x06F0 && code <= 0x06F9) {
      buffer.writeCharCode(0x30 + (code - 0x06F0));
    } else {
      buffer.writeCharCode(code);
    }
  }
  return buffer.toString();
}

const Map<String, String> _zikirCeviriAnahtarlari = {
  'subhanallah': 'zikir_subhanallah',
  'elhamdulillah': 'zikir_elhamdulillah',
  'allahu ekber': 'zikir_allahu_ekber',
  'la ilahe illallah': 'zikir_la_ilahe_illallah',
};

String zikirAdiCevir(String ham) {
  final anahtar = _zikirCeviriAnahtarlari[ham.toLowerCase()];
  if (anahtar != null) return ceviri(anahtar);
  return ham.isEmpty ? ham : ham[0].toUpperCase() + ham.substring(1);
}
