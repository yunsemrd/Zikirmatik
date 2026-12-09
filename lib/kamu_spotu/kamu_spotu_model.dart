import 'package:flutter/material.dart';

enum KamuSpotuKategori {
  bagimlilik,
  saglikCevre,
  ahlak,
  sosyalHayat,
}

class KamuSpotuIcerik {
  final String baslik;
  final String slogan;
  final String neden;
  final String delilTuru;
  final String delilMetni;
  final String delilKaynagi;
  final List<String> adimlar;
  final String destekHatti;

  const KamuSpotuIcerik({
    required this.baslik,
    required this.slogan,
    required this.neden,
    required this.delilTuru,
    required this.delilMetni,
    required this.delilKaynagi,
    required this.adimlar,
    this.destekHatti = '',
  });
}

class KamuSpotuMeta {
  final String id;
  final KamuSpotuKategori kategori;
  final IconData ikon;
  final Color vurguRengi;
  final bool birakilabilirMi;

  const KamuSpotuMeta({
    required this.id,
    required this.kategori,
    required this.ikon,
    required this.vurguRengi,
    this.birakilabilirMi = false,
  });
}

class KamuSpotu {
  final KamuSpotuMeta meta;
  final KamuSpotuIcerik tr;
  final KamuSpotuIcerik en;
  final Map<String, KamuSpotuIcerik> ekDiller;

  const KamuSpotu({
    required this.meta,
    required this.tr,
    required this.en,
    this.ekDiller = const {},
  });

  String get id => meta.id;
  KamuSpotuKategori get kategori => meta.kategori;
  IconData get ikon => meta.ikon;
  Color get vurguRengi => meta.vurguRengi;
  bool get birakilabilirMi => meta.birakilabilirMi;

  KamuSpotuIcerik icerik(String dil) {
    if (dil == 'tr') return tr;
    if (dil == 'en') return en;
    return ekDiller[dil] ?? en;
  }

  String baslik(String dil) => icerik(dil).baslik;
  String slogan(String dil) => icerik(dil).slogan;
  String neden(String dil) => icerik(dil).neden;
  String delilTuru(String dil) => icerik(dil).delilTuru;
  String delilMetni(String dil) => icerik(dil).delilMetni;
  String delilKaynagi(String dil) => icerik(dil).delilKaynagi;
  List<String> adimlar(String dil) => icerik(dil).adimlar;
  String destekHatti(String dil) => icerik(dil).destekHatti;
}

const List<KamuSpotuMeta> kamuSpotuMetaListesi = [
  KamuSpotuMeta(
    id: 'sigara',
    kategori: KamuSpotuKategori.bagimlilik,
    ikon: Icons.smoke_free_rounded,
    vurguRengi: Color(0xFFA85D4E),
    birakilabilirMi: true,
  ),
  KamuSpotuMeta(
    id: 'alkol',
    kategori: KamuSpotuKategori.bagimlilik,
    ikon: Icons.no_drinks_rounded,
    vurguRengi: Color(0xFFB37D4E),
    birakilabilirMi: true,
  ),
  KamuSpotuMeta(
    id: 'madde',
    kategori: KamuSpotuKategori.bagimlilik,
    ikon: Icons.health_and_safety_rounded,
    vurguRengi: Color(0xFFA85D4E),
    birakilabilirMi: true,
  ),
  KamuSpotuMeta(
    id: 'kumar',
    kategori: KamuSpotuKategori.bagimlilik,
    ikon: Icons.gpp_bad_rounded,
    vurguRengi: Color(0xFFB89652),
    birakilabilirMi: true,
  ),
  KamuSpotuMeta(
    id: 'ekran',
    kategori: KamuSpotuKategori.bagimlilik,
    ikon: Icons.phonelink_off_rounded,
    vurguRengi: Color(0xFF5D7B8A),
    birakilabilirMi: true,
  ),
  KamuSpotuMeta(
    id: 'zararli_gida',
    kategori: KamuSpotuKategori.saglikCevre,
    ikon: Icons.no_food_rounded,
    vurguRengi: Color(0xFF5E8A6E),
    birakilabilirMi: true,
  ),
  KamuSpotuMeta(
    id: 'saglik',
    kategori: KamuSpotuKategori.saglikCevre,
    ikon: Icons.favorite_rounded,
    vurguRengi: Color(0xFF5E8A6E),
  ),
  KamuSpotuMeta(
    id: 'israf',
    kategori: KamuSpotuKategori.saglikCevre,
    ikon: Icons.water_drop_rounded,
    vurguRengi: Color(0xFF5D7B8A),
  ),
  KamuSpotuMeta(
    id: 'cevre',
    kategori: KamuSpotuKategori.saglikCevre,
    ikon: Icons.eco_rounded,
    vurguRengi: Color(0xFF5E8A6E),
  ),
  KamuSpotuMeta(
    id: 'giybet',
    kategori: KamuSpotuKategori.ahlak,
    ikon: Icons.record_voice_over_rounded,
    vurguRengi: Color(0xFFB89652),
  ),
  KamuSpotuMeta(
    id: 'ofke',
    kategori: KamuSpotuKategori.ahlak,
    ikon: Icons.self_improvement_rounded,
    vurguRengi: Color(0xFFB37D4E),
  ),
  KamuSpotuMeta(
    id: 'emanet_soz',
    kategori: KamuSpotuKategori.ahlak,
    ikon: Icons.handshake_outlined,
    vurguRengi: Color(0xFFB89652),
  ),
  KamuSpotuMeta(
    id: 'mahremiyet',
    kategori: KamuSpotuKategori.ahlak,
    ikon: Icons.lock_person_outlined,
    vurguRengi: Color(0xFF5D7B8A),
  ),
  KamuSpotuMeta(
    id: 'anne_baba',
    kategori: KamuSpotuKategori.sosyalHayat,
    ikon: Icons.family_restroom_rounded,
    vurguRengi: Color(0xFFA68B5B),
  ),
  KamuSpotuMeta(
    id: 'kul_hakki',
    kategori: KamuSpotuKategori.sosyalHayat,
    ikon: Icons.balance_rounded,
    vurguRengi: Color(0xFF5D7B8A),
  ),
  KamuSpotuMeta(
    id: 'faiz_borc',
    kategori: KamuSpotuKategori.sosyalHayat,
    ikon: Icons.account_balance_wallet_outlined,
    vurguRengi: Color(0xFFB89652),
  ),
  KamuSpotuMeta(
    id: 'komsu_hakki',
    kategori: KamuSpotuKategori.sosyalHayat,
    ikon: Icons.home_work_outlined,
    vurguRengi: Color(0xFFA68B5B),
  ),
  KamuSpotuMeta(
    id: 'is_ahlaki',
    kategori: KamuSpotuKategori.sosyalHayat,
    ikon: Icons.verified_user_outlined,
    vurguRengi: Color(0xFF5E8A6E),
  ),
];

String kamuSpotuKategoriEtiketi(KamuSpotuKategori? kategori, String dil) {
  final sozluk = switch (kategori) {
    null => _etiketTumu,
    KamuSpotuKategori.bagimlilik => _etiketBagimlilik,
    KamuSpotuKategori.saglikCevre => _etiketSaglikCevre,
    KamuSpotuKategori.ahlak => _etiketAhlak,
    KamuSpotuKategori.sosyalHayat => _etiketSosyalHayat,
  };
  return sozluk[dil] ?? sozluk['en']!;
}

const Map<String, String> _etiketTumu = {
  'tr': 'Tümü',
  'en': 'All',
  'ar': 'الكل',
  'de': 'Alle',
  'fr': 'Tout',
  'ru': 'Все',
  'az': 'Hamısı',
  'uz': 'Barchasi',
  'kk': 'Барлығы',
  'fa': 'همه',
  'ur': 'سب',
  'id': 'Semua',
  'ms': 'Semua',
  'es': 'Todo',
  'it': 'Tutto',
  'nl': 'Alles',
  'bs': 'Sve',
  'sq': 'Të gjitha',
};

const Map<String, String> _etiketBagimlilik = {
  'tr': 'Bağımlılıklar',
  'en': 'Addictions',
  'ar': 'الإدمان والعادات',
  'de': 'Süchte',
  'fr': 'Dépendances',
  'ru': 'Зависимости',
  'az': 'Asılılıqlar',
  'uz': 'Qaramliklar',
  'kk': 'Тәуелділіктер',
  'fa': 'اعتیادها',
  'ur': 'نشہ اور لت',
  'id': 'Kecanduan',
  'ms': 'Ketagihan',
  'es': 'Adicciones',
  'it': 'Dipendenze',
  'nl': 'Verslavingen',
  'bs': 'Ovisnosti',
  'sq': 'Varësitë',
};

const Map<String, String> _etiketSaglikCevre = {
  'tr': 'Sağlık & Çevre',
  'en': 'Health & Nature',
  'ar': 'الصحة والبيئة',
  'de': 'Gesundheit & Natur',
  'fr': 'Santé & Nature',
  'ru': 'Здоровье и природа',
  'az': 'Sağlamlıq və Ətraf Mühit',
  'uz': 'Salomatlik va Tabiat',
  'kk': 'Денсаулық және табиғат',
  'fa': 'سلامت و محیط زیست',
  'ur': 'صحت اور ماحول',
  'id': 'Kesehatan & Alam',
  'ms': 'Kesihatan & Alam',
  'es': 'Salud y Naturaleza',
  'it': 'Salute e Natura',
  'nl': 'Gezondheid & Natuur',
  'bs': 'Zdravlje i priroda',
  'sq': 'Shëndeti & Natyra',
};

const Map<String, String> _etiketAhlak = {
  'tr': 'Ahlak & Dil',
  'en': 'Character',
  'ar': 'الأخلاق واللسان',
  'de': 'Charakter & Moral',
  'fr': 'Éthique & Parole',
  'ru': 'Нравственность',
  'az': 'Əxlaq və Dil',
  'uz': 'Axloq va Til',
  'kk': 'Әдеп және мінез',
  'fa': 'اخلاق و زبان',
  'ur': 'اخلاق و زبان',
  'id': 'Akhlak & Lisan',
  'ms': 'Akhlak & Pertuturan',
  'es': 'Ética y Carácter',
  'it': 'Etica e Carattere',
  'nl': 'Karakter & Moraal',
  'bs': 'Ahlak i govor',
  'sq': 'Morali & Gjuha',
};

const Map<String, String> _etiketSosyalHayat = {
  'tr': 'Aile & Toplum',
  'en': 'Family & Society',
  'ar': 'الأسرة والمجتمع',
  'de': 'Familie & Gesellschaft',
  'fr': 'Famille & Société',
  'ru': 'Семья и общество',
  'az': 'Ailə və Cəmiyyət',
  'uz': 'Oila va Jamiyat',
  'kk': 'Отбасы және қоғам',
  'fa': 'خانواده و جامعه',
  'ur': 'خاندان اور معاشرہ',
  'id': 'Keluarga & Masyarakat',
  'ms': 'Keluarga & Masyarakat',
  'es': 'Familia y Sociedad',
  'it': 'Famiglia e Società',
  'nl': 'Familie & Samenleving',
  'bs': 'Porodica i društvo',
  'sq': 'Familja & Shoqëria',
};
