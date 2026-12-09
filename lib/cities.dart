import 'languages.dart';
import 'storage_service.dart';

const List<String> turkiyeSehirleri = [
  "ADANA",
  "ADIYAMAN",
  "AFYONKARAHİSAR",
  "AĞRI",
  "AKSARAY",
  "AMASYA",
  "ANKARA",
  "ANTALYA",
  "ARDAHAN",
  "ARTVİN",
  "AYDIN",
  "BALIKESİR",
  "BARTIN",
  "BATMAN",
  "BAYBURT",
  "BİLECİK",
  "BİNGÖL",
  "BİTLİS",
  "BOLU",
  "BURDUR",
  "BURSA",
  "ÇANAKKALE",
  "ÇANKIRI",
  "ÇORUM",
  "DENİZLİ",
  "DİYARBAKIR",
  "DÜZCE",
  "EDİRNE",
  "ELAZIĞ",
  "ERZİNCAN",
  "ERZURUM",
  "ESKİŞEHİR",
  "GAZİANTEP",
  "GİRESUN",
  "GÜMÜŞHANE",
  "HAKKARİ",
  "HATAY",
  "IĞDIR",
  "ISPARTA",
  "İSTANBUL",
  "İZMİR",
  "KAHRAMANMARAŞ",
  "KARABÜK",
  "KARAMAN",
  "KARS",
  "KASTAMONU",
  "KAYSERİ",
  "KIRIKKALE",
  "KIRKLARELİ",
  "KIRŞEHİR",
  "KİLİS",
  "KOCAELİ",
  "KONYA",
  "KÜTAHYA",
  "MALATYA",
  "MANİSA",
  "MARDİN",
  "MERSİN",
  "MUĞLA",
  "MUŞ",
  "NEVŞEHİR",
  "NİĞDE",
  "ORDU",
  "OSMANİYE",
  "RİZE",
  "SAKARYA",
  "SAMSUN",
  "SİİRT",
  "SİNOP",
  "SİVAS",
  "ŞANLIURFA",
  "ŞIRNAK",
  "TEKİRDAĞ",
  "TOKAT",
  "TRABZON",
  "TUNCELİ",
  "UŞAK",
  "VAN",
  "YALOVA",
  "YOZGAT",
  "ZONGULDAK"
];

enum Kita { avrupa, ortaDogu, asya, afrika, amerika }

const List<Kita> kitaSirasi = [
  Kita.avrupa,
  Kita.ortaDogu,
  Kita.asya,
  Kita.afrika,
  Kita.amerika,
];

class DunyaUlke {
  final String ad;

  final Kita kita;

  final List<String> sehirler;

  const DunyaUlke(this.ad, this.kita, this.sehirler);
}

const List<DunyaUlke> dunyaUlkeleri = [
  DunyaUlke('ALMANYA (GERMANY)', Kita.avrupa, [
    'BERLİN',
    'KÖLN (COLOGNE)',
    'FRANKFURT',
    'MÜNİH (MUNICH)',
  ]),
  DunyaUlke('ARNAVUTLUK (ALBANIA)', Kita.avrupa, ['TİRAN (TIRANA)']),
  DunyaUlke('AVUSTURYA (AUSTRIA)', Kita.avrupa, ['VİYANA (VIENNA)']),
  DunyaUlke('BELÇİKA (BELGIUM)', Kita.avrupa, ['BRÜKSEL (BRUSSELS)']),
  DunyaUlke('BOSNA-HERSEK (BOSNIA AND HERZEGOVINA)', Kita.avrupa, [
    'SARAYBOSNA (SARAJEVO)',
  ]),
  DunyaUlke('FİNLANDİYA (FINLAND)', Kita.avrupa, ['HELSİNKİ']),
  DunyaUlke('FRANSA (FRANCE)', Kita.avrupa, ['PARİS']),
  DunyaUlke('HOLLANDA (NETHERLANDS)', Kita.avrupa, ['AMSTERDAM']),
  DunyaUlke('İNGİLTERE (UNITED KINGDOM)', Kita.avrupa, ['LONDRA (LONDON)']),
  DunyaUlke('İSPANYA (SPAIN)', Kita.avrupa, ['MADRİD']),
  DunyaUlke('İSVEÇ (SWEDEN)', Kita.avrupa, ['STOCKHOLM']),
  DunyaUlke('İTALYA (ITALY)', Kita.avrupa, ['ROMA (ROME)']),
  DunyaUlke('KUZEY MAKEDONYA (NORTH MACEDONIA)', Kita.avrupa, [
    'ÜSKÜP (SKOPJE)',
  ]),
  DunyaUlke('NORVEÇ (NORWAY)', Kita.avrupa, ['OSLO']),
  DunyaUlke('POLONYA (POLAND)', Kita.avrupa, ['VARŞOVA (WARSAW)']),
  DunyaUlke('RUSYA (RUSSIA)', Kita.avrupa, ['MOSKOVA (MOSCOW)']),

  DunyaUlke('BAE (UNITED ARAB EMIRATES)', Kita.ortaDogu, ['DUBAİ']),
  DunyaUlke('FİLİSTİN (PALESTINE)', Kita.ortaDogu, ['KUDÜS (JERUSALEM)']),
  DunyaUlke('IRAK (IRAQ)', Kita.ortaDogu, ['BAĞDAT (BAGHDAD)']),
  DunyaUlke('KATAR (QATAR)', Kita.ortaDogu, ['DOHA']),
  DunyaUlke('KUVEYT (KUWAIT)', Kita.ortaDogu, ['KUVEYT (KUWAIT)']),
  DunyaUlke('SUUDİ ARABİSTAN (SAUDI ARABIA)', Kita.ortaDogu, [
    'MEKKE (MECCA)',
    'MEDİNE (MEDINA)',
    'RİYAD (RIYADH)',
  ]),
  DunyaUlke('SURİYE (SYRIA)', Kita.ortaDogu, ['ŞAM (DAMASCUS)']),

  DunyaUlke('AFGANİSTAN (AFGHANISTAN)', Kita.asya, ['KABİL (KABUL)']),
  DunyaUlke('AZERBAYCAN (AZERBAIJAN)', Kita.asya, ['BAKÜ (BAKU)']),
  DunyaUlke('ÇİN (CHINA)', Kita.asya, ['PEKİN (BEIJING)']),
  DunyaUlke('ENDONEZYA (INDONESIA)', Kita.asya, ['CAKARTA (JAKARTA)']),
  DunyaUlke('JAPONYA (JAPAN)', Kita.asya, ['TOKYO']),
  DunyaUlke('KAZAKİSTAN (KAZAKHSTAN)', Kita.asya, ['ALMATI (ALMATY)']),
  DunyaUlke('KIRGIZİSTAN (KYRGYZSTAN)', Kita.asya, ['BİŞKEK (BISHKEK)']),
  DunyaUlke('MALEZYA (MALAYSIA)', Kita.asya, ['KUALA LUMPUR']),
  DunyaUlke('ÖZBEKİSTAN (UZBEKISTAN)', Kita.asya, ['TAŞKENT (TASHKENT)']),
  DunyaUlke('PAKİSTAN (PAKISTAN)', Kita.asya, ['İSLAMABAD']),
  DunyaUlke('SİNGAPUR (SINGAPORE)', Kita.asya, ['SİNGAPUR']),
  DunyaUlke('TÜRKMENİSTAN (TURKMENISTAN)', Kita.asya, [
    'AŞKABAT (ASHGABAT)',
  ]),

  DunyaUlke('MISIR (EGYPT)', Kita.afrika, ['KAHİRE (CAIRO)']),

  DunyaUlke('ABD (USA)', Kita.amerika, [
    'NEW YORK',
    'LOS ANGELES',
    'CHICAGO',
  ]),
  DunyaUlke('KANADA (CANADA)', Kita.amerika, ['TORONTO']),
];

String kitaAnahtari(Kita kita) {
  switch (kita) {
    case Kita.avrupa:
      return 'kita_avrupa';
    case Kita.ortaDogu:
      return 'kita_orta_dogu';
    case Kita.asya:
      return 'kita_asya';
    case Kita.afrika:
      return 'kita_afrika';
    case Kita.amerika:
      return 'kita_amerika';
  }
}

final List<String> dunyaSehirleri = [
  for (final ulke in dunyaUlkeleri) ...ulke.sehirler,
];

final List<String> tumSehirler = [
  ...turkiyeSehirleri,
  ...dunyaSehirleri,
];

final Map<String, DunyaUlke> _sehirUlkeMap = {
  for (final ulke in dunyaUlkeleri)
    for (final sehir in ulke.sehirler) sehir: ulke,
};

final Map<String, DunyaUlke> _ulkeAdMap = {
  for (final ulke in dunyaUlkeleri) ulke.ad: ulke,
};

DunyaUlke? ulkeBul(String sehir) => _sehirUlkeMap[sehir];

DunyaUlke? ulkeAdBul(String? ad) =>
    (ad == null || ad.isEmpty) ? null : _ulkeAdMap[ad];

String _aramaAnahtariHesapla(String metin) {
  return metin
      .toUpperCase()
      .replaceAll('İ', 'I')
      .replaceAll('Ş', 'S')
      .replaceAll('Ğ', 'G')
      .replaceAll('Ü', 'U')
      .replaceAll('Ö', 'O')
      .replaceAll('Ç', 'C')
      .trim();
}

const int _maxDinamikOnbellek = 512;

void _sinirliEkle(Map<String, String> cache, String anahtar, String deger) {
  if (cache.length >= _maxDinamikOnbellek) {
    cache.remove(cache.keys.first);
  }
  cache[anahtar] = deger;
}

String aramaAnahtari(String metin) {
  final sabit = _sabitAramaAnahtari[metin];
  if (sabit != null) return sabit;
  final cached = _dinamikAramaAnahtari[metin];
  if (cached != null) return cached;
  final hesaplanan = _aramaAnahtariHesapla(metin);
  if (metin.length <= 120) {
    _sinirliEkle(_dinamikAramaAnahtari, metin, hesaplanan);
  }
  return hesaplanan;
}

const Map<String, String> _bilinenYabanciSehirler = {
  'SİNGAPUR': 'SINGAPORE',
  'İSLAMABAD': 'ISLAMABAD',
  'HELSİNKİ': 'HELSINKI',
  'BERLİN': 'BERLIN',
  'PARİS': 'PARIS',
  'MADRİD': 'MADRID',
  'DUBAİ': 'DUBAI',
  'AMSTERDAM': 'AMSTERDAM',
  'STOCKHOLM': 'STOCKHOLM',
  'OSLO': 'OSLO',
  'DOHA': 'DOHA',
  'TOKYO': 'TOKYO',
  'KUALA LUMPUR': 'KUALA LUMPUR',
  'NEW YORK': 'NEW YORK',
  'LOS ANGELES': 'LOS ANGELES',
  'CHICAGO': 'CHICAGO',
  'TORONTO': 'TORONTO',
};

String? _parantezIci(String metin) {
  final bas = metin.indexOf('(');
  if (bas == -1) return null;
  final son = metin.indexOf(')', bas + 1);
  if (son > bas + 1) {
    return metin.substring(bas + 1, son).trim();
  }
  return null;
}

String _parantezDisi(String metin) {
  final bas = metin.indexOf('(');
  if (bas != -1) {
    final son = metin.indexOf(')', bas + 1);
    if (son > bas) {
      final on = metin.substring(0, bas).trim();
      final arka = metin.substring(son + 1).trim();
      final birlesik = [
        if (on.isNotEmpty) on,
        if (arka.isNotEmpty) arka,
      ].join(' ').trim();
      if (birlesik.isNotEmpty) return birlesik;
    }
  }
  return metin.trim();
}

String _sehirAdiTrHesapla(String sehir) {
  final dis = _parantezDisi(sehir);
  if (dis.isNotEmpty) return dis;
  return _parantezIci(sehir) ?? sehir.trim();
}

String _sehirAdiYabanciHesapla(String sehir) {
  final parantez = _parantezIci(sehir);
  if (parantez != null && parantez.isNotEmpty) return parantez;
  final dis = _parantezDisi(sehir);
  return _bilinenYabanciSehirler[dis] ?? dis.replaceAll('İ', 'I');
}

String _ulkeAdiTrHesapla(String ulkeAd) {
  final dis = _parantezDisi(ulkeAd);
  if (dis.isNotEmpty) return dis;
  return _parantezIci(ulkeAd) ?? ulkeAd.trim();
}

String _ulkeAdiYabanciHesapla(String ulkeAd) {
  final parantez = _parantezIci(ulkeAd);
  if (parantez != null && parantez.isNotEmpty) return parantez;
  return _parantezDisi(ulkeAd).replaceAll('İ', 'I');
}

final Map<String, String> _sehirAdTrSabit = {
  for (final s in tumSehirler) s: _sehirAdiTrHesapla(s),
};
final Map<String, String> _sehirAdYabanciSabit = {
  for (final s in tumSehirler) s: _sehirAdiYabanciHesapla(s),
};
final Map<String, String> _ulkeAdTrSabit = {
  for (final u in dunyaUlkeleri) u.ad: _ulkeAdiTrHesapla(u.ad),
};
final Map<String, String> _ulkeAdYabanciSabit = {
  for (final u in dunyaUlkeleri) u.ad: _ulkeAdiYabanciHesapla(u.ad),
};

final Map<String, String> _sabitAramaAnahtari = {
  for (final s in tumSehirler) ...{
    s: _aramaAnahtariHesapla(s),
    _sehirAdTrSabit[s]!: _aramaAnahtariHesapla(_sehirAdTrSabit[s]!),
    _sehirAdYabanciSabit[s]!: _aramaAnahtariHesapla(_sehirAdYabanciSabit[s]!),
  },
  for (final u in dunyaUlkeleri) ...{
    u.ad: _aramaAnahtariHesapla(u.ad),
    _ulkeAdTrSabit[u.ad]!: _aramaAnahtariHesapla(_ulkeAdTrSabit[u.ad]!),
    _ulkeAdYabanciSabit[u.ad]!: _aramaAnahtariHesapla(_ulkeAdYabanciSabit[u.ad]!),
  },
};

final Map<String, String> _dinamikAramaAnahtari = <String, String>{};
final Map<String, String> _sehirAdTrOnbellek = <String, String>{};
final Map<String, String> _sehirAdYabanciOnbellek = <String, String>{};
final Map<String, String> _ulkeAdTrOnbellek = <String, String>{};
final Map<String, String> _ulkeAdYabanciOnbellek = <String, String>{};

String sehirAdiGoster(String sehir, [String? dilKodu]) {
  final dil = dilKodu ?? LanguageManager.current;
  if (sehir == StorageService.varsayilanSehir) {
    return dilSozlugu[dil]?['varsayilan_sehir'] ??
        dilSozlugu['en']?['varsayilan_sehir'] ??
        ceviri('varsayilan_sehir');
  }
  if (dil == 'tr') {
    final sabit = _sehirAdTrSabit[sehir];
    if (sabit != null) return sabit;
    final cached = _sehirAdTrOnbellek[sehir];
    if (cached != null) return cached;
    final sonuc = _sehirAdiTrHesapla(sehir);
    _sinirliEkle(_sehirAdTrOnbellek, sehir, sonuc);
    return sonuc;
  }
  final sabit = _sehirAdYabanciSabit[sehir];
  if (sabit != null) return sabit;
  final cached = _sehirAdYabanciOnbellek[sehir];
  if (cached != null) return cached;
  final sonuc = _sehirAdiYabanciHesapla(sehir);
  _sinirliEkle(_sehirAdYabanciOnbellek, sehir, sonuc);
  return sonuc;
}

String ulkeAdiGoster(String ulkeAd, [String? dilKodu]) {
  final dil = dilKodu ?? LanguageManager.current;
  if (dil == 'tr') {
    final sabit = _ulkeAdTrSabit[ulkeAd];
    if (sabit != null) return sabit;
    final cached = _ulkeAdTrOnbellek[ulkeAd];
    if (cached != null) return cached;
    final sonuc = _ulkeAdiTrHesapla(ulkeAd);
    _sinirliEkle(_ulkeAdTrOnbellek, ulkeAd, sonuc);
    return sonuc;
  }
  final sabit = _ulkeAdYabanciSabit[ulkeAd];
  if (sabit != null) return sabit;
  final cached = _ulkeAdYabanciOnbellek[ulkeAd];
  if (cached != null) return cached;
  final sonuc = _ulkeAdiYabanciHesapla(ulkeAd);
  _sinirliEkle(_ulkeAdYabanciOnbellek, ulkeAd, sonuc);
  return sonuc;
}
