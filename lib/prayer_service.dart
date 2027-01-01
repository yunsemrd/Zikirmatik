import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'cities.dart';
import 'storage_service.dart';

const int _maksimumPaketSikistirilmisBoyut = 12 * 1024 * 1024;
const int _maksimumPaketAcilmisBoyut = 32 * 1024 * 1024;
const int _maksimumJsonYanitBoyut = 4 * 1024 * 1024;

class _SinirliByteSink implements Sink<List<int>> {
  _SinirliByteSink(this.maksBoyut);

  final int maksBoyut;
  final BytesBuilder _builder = BytesBuilder(copy: false);
  int _toplam = 0;

  @override
  void add(List<int> data) {
    _toplam += data.length;
    if (_toplam > maksBoyut) {
      throw const FormatException('Vakit paketi boyutu sınırı aşıldı');
    }
    _builder.add(data);
  }

  @override
  void close() {}

  Uint8List takeBytes() => _builder.takeBytes();
}

Uint8List _guvenliGzipAc(Uint8List bytes, int maksBoyut) {
  final cikis = _SinirliByteSink(maksBoyut);
  final donusum = gzip.decoder.startChunkedConversion(cikis);
  const parcaBoyutu = 64 * 1024;
  for (var ofset = 0; ofset < bytes.length; ofset += parcaBoyutu) {
    final bitis = (ofset + parcaBoyutu < bytes.length)
        ? ofset + parcaBoyutu
        : bytes.length;
    donusum.add(bytes.sublist(ofset, bitis));
  }
  donusum.close();
  return cikis.takeBytes();
}

final RegExp _paketYmdRegex = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
final RegExp _paketSaatRegex = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

({String timezone, List<Map<String, String>>? gunler})
_trVakitPaketiniCozVeFiltrele(
  ({Uint8List bytes, int beklenenYil, String ilceIdStr, String bugunIso}) girdi,
) {
  if (girdi.bytes.length > _maksimumPaketSikistirilmisBoyut) {
    throw const FormatException('Vakit paketi boyutu sınırı aşıldı');
  }
  final acilmis = _guvenliGzipAc(girdi.bytes, _maksimumPaketAcilmisBoyut);
  final metin = utf8.decode(acilmis);
  final decoded = json.decode(metin);
  if (decoded is! Map) {
    throw const FormatException('Geçersiz vakit paketi');
  }

  final yil = decoded['yil'];
  if (yil is! int || yil != girdi.beklenenYil) {
    throw const FormatException('Vakit paketi yılı uyumsuz');
  }

  final illerRaw = decoded['iller'];
  if (illerRaw is! Map || illerRaw.isEmpty) {
    throw const FormatException('Vakit paketi il listesi boş');
  }

  final tzHam = decoded['timezone']?.toString().trim() ?? '';
  final timezone = tzHam.isNotEmpty ? tzHam : 'Europe/Istanbul';

  if (!illerRaw.containsKey(girdi.ilceIdStr)) {
    return (timezone: timezone, gunler: null);
  }

  final satirlarRaw = illerRaw[girdi.ilceIdStr];
  if (satirlarRaw is! List || satirlarRaw.isEmpty) {
    throw const FormatException('İlçe vakit listesi boş');
  }

  final gunHaritasi = <String, Map<String, String>>{};
  var gecerliSatirSayisi = 0;
  var beklenenYilSatirSayisi = 0;

  for (final row in satirlarRaw) {
    if (row is! List || row.length < 7) {
      throw const FormatException('Geçersiz vakit satırı');
    }
    final iso = row[0].toString().trim();
    final m = _paketYmdRegex.firstMatch(iso);
    if (m == null) {
      throw const FormatException('Geçersiz vakit tarihi');
    }
    final y = int.parse(m.group(1)!);
    final ayNum = int.parse(m.group(2)!);
    final gunNum = int.parse(m.group(3)!);
    final gecerliYil =
        y == girdi.beklenenYil || (y == girdi.beklenenYil + 1 && ayNum == 1);
    if (!gecerliYil || ayNum < 1 || ayNum > 12 || gunNum < 1 || gunNum > 31) {
      throw const FormatException('Geçersiz tarih aralığı');
    }
    final kontrol = DateTime.utc(y, ayNum, gunNum);
    if (kontrol.year != y || kontrol.month != ayNum || kontrol.day != gunNum) {
      throw const FormatException('Geçersiz takvim tarihi');
    }

    final imsak = row[1].toString().trim();
    final gunes = row[2].toString().trim();
    final ogle = row[3].toString().trim();
    final ikindi = row[4].toString().trim();
    final aksam = row[5].toString().trim();
    final yatsi = row[6].toString().trim();

    if (!_paketSaatRegex.hasMatch(imsak) ||
        !_paketSaatRegex.hasMatch(gunes) ||
        !_paketSaatRegex.hasMatch(ogle) ||
        !_paketSaatRegex.hasMatch(ikindi) ||
        !_paketSaatRegex.hasMatch(aksam) ||
        !_paketSaatRegex.hasMatch(yatsi)) {
      throw const FormatException('Geçersiz vakit saati');
    }

    gecerliSatirSayisi++;
    if (y == girdi.beklenenYil) {
      beklenenYilSatirSayisi++;
    }
    if (girdi.bugunIso.isEmpty || iso.compareTo(girdi.bugunIso) >= 0) {
      final ay = m.group(2)!;
      final gun = m.group(3)!;
      gunHaritasi[iso] = {
        'tarih': '$gun.$ay.${m.group(1)!}',
        'iso': iso,
        'imsak': imsak,
        'gunes': gunes,
        'ogle': ogle,
        'ikindi': ikindi,
        'aksam': aksam,
        'yatsi': yatsi,
      };
    }
  }

  if (gecerliSatirSayisi == 0 || beklenenYilSatirSayisi == 0) {
    throw const FormatException('Vakit paketinde geçerli gün yok');
  }

  final sirali = gunHaritasi.values.toList()
    ..sort((a, b) => (a['iso'] ?? '').compareTo(b['iso'] ?? ''));
  return (timezone: timezone, gunler: sirali);
}

class PrayerService {
  static http.Client httpClient = http.Client();

  static final Map<String, Future<Map<String, dynamic>>> _ucanIstekler = {};
  static final Map<String, int> _ucanIstekNesilleri = {};

  static final Map<String, Future<List<Map<String, String>>>>
  _ucanAylikIstekler = {};
  static final Map<String, int> _ucanAylikIstekNesilleri = {};

  static final Map<String, Future<Map<String, dynamic>>>
  _ucanKoordinatIstekler = {};
  static final Map<String, int?> _ucanKoordinatNesilleri = {};

  static final Map<String, DateTime> _sonHatalar = {};

  static final Map<
    String,
    ({
      List<Map<String, String>> aylik,
      String? timezone,
      double? lat,
      double? lon,
    })
  >
  _aylikOnbellek = {};

  static final Map<String, DateTime> _aylikOnbellekZamani = {};

  static final Map<String, DateTime> _sonAylikArkaPlanDenemeleri = {};

  static final Map<String, DateTime> _saglayiciBekleme = {};

  static final Map<
    int,
    Future<
      ({
        Uint8List bytes,
        int dogrulamaIlceId,
        String bugunIso,
        List<Map<String, String>>? gunler,
      })
    >
  >
  _ucanPaketIndirmeleri = {};

  static final Map<int, DateTime> _paketHataBekleme = {};
  static final Map<int, int> _paketHataSayilari = {};

  static Future<void>? _sonAylikArkaPlanIslemi;
  static Future<void> _diskCacheSirasi = Future<void>.value();
  static int _aktifSehirNesli = 0;
  static String _aktifSehirAnahtari = '';
  static const String _kAtomikTekGun = 'cache_vakitler_atomik_v1';
  static const String _kAtomikAylik = 'cache_aylik_vakitler_atomik_v1';

  static void _aktifSehirIsaretle(String city) {
    final norm = _normalize(city);
    if (_aktifSehirAnahtari != norm) {
      _aktifSehirAnahtari = norm;
      _aktifSehirNesli++;
    }
  }

  static Future<void> _diskCacheSiradaYaz(Future<void> Function() islem) {
    final gorev = _diskCacheSirasi.catchError((_) {}).then((_) => islem());
    _diskCacheSirasi = gorev;
    return gorev;
  }

  @visibleForTesting
  static DateTime? debugSunniSimdi;

  @visibleForTesting
  static Future<Directory> Function()? debugPaketDiziniGetir;

  static final Set<String> _normalizeTurkiyeSehirleri = {
    for (final s in turkiyeSehirleri) _normalize(s),
  };

  static const Duration _hataBekleme = Duration(seconds: 30);

  @visibleForTesting
  static void debugResetCaches() {
    _ucanIstekler.clear();
    _ucanIstekNesilleri.clear();
    _ucanAylikIstekler.clear();
    _ucanAylikIstekNesilleri.clear();
    _ucanKoordinatIstekler.clear();
    _ucanKoordinatNesilleri.clear();
    _sonHatalar.clear();
    _aylikOnbellek.clear();
    _aylikOnbellekZamani.clear();
    _sonAylikArkaPlanDenemeleri.clear();
    _saglayiciBekleme.clear();
    _ucanPaketIndirmeleri.clear();
    _paketHataBekleme.clear();
    _paketHataSayilari.clear();
    _sonAylikArkaPlanIslemi = null;
    _diskCacheSirasi = Future<void>.value();
    _aktifSehirNesli = 0;
    _aktifSehirAnahtari = '';
    debugSunniSimdi = null;
    debugPaketDiziniGetir = null;
  }

  @visibleForTesting
  static Future<void> debugAylikArkaPlanYenilemesiniBekle() async {
    final islem = _sonAylikArkaPlanIslemi;
    if (islem != null) await islem;
  }

  static const Map<String, int> diyanetIlceKodlari = {
    "ADANA": 9146,
    "ADIYAMAN": 9158,
    "AFYONKARAHISAR": 9167,
    "AFYON": 9167,
    "AGRI": 9185,
    "AKSARAY": 9193,
    "AMASYA": 9198,
    "ANKARA": 9206,
    "ANTALYA": 9225,
    "ARDAHAN": 9238,
    "ARTVIN": 9246,
    "AYDIN": 9252,
    "BALIKESIR": 9270,
    "BARTIN": 9285,
    "BATMAN": 9288,
    "BAYBURT": 9295,
    "BILECIK": 9297,
    "BINGOL": 9303,
    "BITLIS": 9311,
    "BOLU": 9315,
    "BURDUR": 9327,
    "BURSA": 9335,
    "CANAKKALE": 9352,
    "CANKIRI": 9359,
    "CORUM": 9370,
    "DENIZLI": 9392,
    "DIYARBAKIR": 9402,
    "DUZCE": 9414,
    "EDIRNE": 9419,
    "ELAZIG": 9432,
    "ERZINCAN": 9440,
    "ERZURUM": 9451,
    "ESKISEHIR": 9470,
    "GAZIANTEP": 9479,
    "GIRESUN": 9494,
    "GUMUSHANE": 9501,
    "HAKKARI": 9507,
    "HATAY": 9515,
    "IGDIR": 9522,
    "ISPARTA": 9528,
    "ISTANBUL": 9541,
    "IZMIR": 9560,
    "KAHRAMANMARAS": 9577,
    "KARABUK": 9581,
    "KARAMAN": 9587,
    "KARS": 9594,
    "KASTAMONU": 9609,
    "KAYSERI": 9620,
    "KILIS": 9629,
    "KIRIKKALE": 9635,
    "KIRKLARELI": 9638,
    "KIRSEHIR": 9646,
    "KOCAELI": 9654,
    "KONYA": 9676,
    "KUTAHYA": 9689,
    "MALATYA": 9703,
    "MANISA": 9716,
    "MARDIN": 9726,
    "MERSIN": 9737,
    "MUGLA": 9747,
    "MUS": 9755,
    "NEVSEHIR": 9760,
    "NIGDE": 9766,
    "ORDU": 9782,
    "OSMANIYE": 9788,
    "RIZE": 9799,
    "SAKARYA": 9807,
    "SAMSUN": 9819,
    "SANLIURFA": 9831,
    "SIIRT": 9839,
    "SINOP": 9847,
    "SIRNAK": 9854,
    "SIVAS": 9868,
    "TEKIRDAG": 9879,
    "TOKAT": 9887,
    "TRABZON": 9905,
    "TUNCELI": 9914,
    "USAK": 9919,
    "VAN": 9930,
    "YALOVA": 9935,
    "YOZGAT": 9949,
    "ZONGULDAK": 9955,
  };

  static const Map<String, String> dunyaUlkeleri = {
    "MECCA": "Saudi Arabia",
    "MEKKE": "Saudi Arabia",
    "MEDINA": "Saudi Arabia",
    "MEDINE": "Saudi Arabia",
    "JERUSALEM": "Palestine",
    "KUDUS": "Palestine",
    "BERLIN": "Germany",
    "LONDON": "United Kingdom",
    "LONDRA": "United Kingdom",
    "PARIS": "France",
    "VIENNA": "Austria",
    "VIYANA": "Austria",
    "AMSTERDAM": "Netherlands",
    "BRUSSELS": "Belgium",
    "BRUKSEL": "Belgium",
    "COLOGNE": "Germany",
    "KOLN": "Germany",
    "FRANKFURT": "Germany",
    "MUNICH": "Germany",
    "MUNIH": "Germany",
    "NEW YORK": "United States",
    "LOS ANGELES": "United States",
    "CHICAGO": "United States",
    "TORONTO": "Canada",
    "CAIRO": "Egypt",
    "KAHIRE": "Egypt",
    "BAGHDAD": "Iraq",
    "BAGDAT": "Iraq",
    "DAMASCUS": "Syria",
    "SAM": "Syria",
    "RIYADH": "Saudi Arabia",
    "RIYAD": "Saudi Arabia",
    "DUBAI": "United Arab Emirates",
    "DOHA": "Qatar",
    "KUWAIT": "Kuwait",
    "KUVEYT": "Kuwait",
    "BAKU": "Azerbaijan",
    "TASHKENT": "Uzbekistan",
    "TASKENT": "Uzbekistan",
    "ALMATY": "Kazakhstan",
    "ALMATI": "Kazakhstan",
    "ASHGABAT": "Turkmenistan",
    "ASKABAT": "Turkmenistan",
    "BISHKEK": "Kyrgyzstan",
    "BISKEK": "Kyrgyzstan",
    "SARAJEVO": "Bosnia and Herzegovina",
    "SARAYBOSNA": "Bosnia and Herzegovina",
    "SKOPJE": "North Macedonia",
    "USKUP": "North Macedonia",
    "TIRANA": "Albania",
    "TIRAN": "Albania",
    "ROME": "Italy",
    "ROMA": "Italy",
    "MADRID": "Spain",
    "STOCKHOLM": "Sweden",
    "OSLO": "Norway",
    "HELSINKI": "Finland",
    "WARSAW": "Poland",
    "VARSOVA": "Poland",
    "MOSCOW": "Russia",
    "MOSKOVA": "Russia",
    "TOKYO": "Japan",
    "BEIJING": "China",
    "PEKIN": "China",
    "SINGAPORE": "Singapore",
    "SINGAPUR": "Singapore",
    "KUALA LUMPUR": "Malaysia",
    "JAKARTA": "Indonesia",
    "CAKARTA": "Indonesia",
    "ISLAMABAD": "Pakistan",
    "KABUL": "Afghanistan",
    "KABIL": "Afghanistan",
  };

  static String _normalize(String input) {
    return input
        .replaceAll('İ', 'I')
        .replaceAll('I', 'I')
        .replaceAll('ı', 'i')
        .replaceAll('i', 'i')
        .replaceAll('Ş', 'S')
        .replaceAll('ş', 's')
        .replaceAll('Ğ', 'G')
        .replaceAll('ğ', 'g')
        .replaceAll('Ü', 'U')
        .replaceAll('ü', 'u')
        .replaceAll('Ö', 'O')
        .replaceAll('ö', 'o')
        .replaceAll('Ç', 'C')
        .replaceAll('ç', 'c')
        .toUpperCase()
        .trim();
  }

  static String _cleanCityName(String city) {
    final startIndex = city.indexOf('(');
    if (startIndex != -1) {
      final endIndex = city.indexOf(')', startIndex + 1);
      if (endIndex > startIndex + 1) {
        final inner = city.substring(startIndex + 1, endIndex).trim();
        if (inner.isNotEmpty) return inner;
      }
      if (endIndex > startIndex) {
        final once = city.substring(0, startIndex).trim();
        final sonra = city.substring(endIndex + 1).trim();
        final dis = [
          if (once.isNotEmpty) once,
          if (sonra.isNotEmpty) sonra,
        ].join(' ');
        if (dis.isNotEmpty) return dis;
      }
    }
    return city.trim();
  }

  static Future<Map<String, dynamic>> fetchPrayerTimes(
    String city, {
    bool force = false,
  }) {
    if (city.trim().isEmpty || city == StorageService.varsayilanSehir) {
      return Future.error(Exception('Vakitler için bir şehir seçilmedi.'));
    }
    final anahtar = '${_normalize(city)}|${_ayarImzasi()}';
    _aktifSehirIsaretle(city);
    final istekNesli = _aktifSehirNesli;

    final forceAnahtar = '$anahtar|force';
    final ucanForce = _ucanIstekler[forceAnahtar];
    if (ucanForce != null && _ucanIstekNesilleri[forceAnahtar] == istekNesli) {
      return ucanForce;
    }
    if (!force) {
      final ucan = _ucanIstekler[anahtar];
      if (ucan != null && _ucanIstekNesilleri[anahtar] == istekNesli) {
        return ucan;
      }
    }

    final sonHata = _sonHatalar[anahtar];
    if (!force && sonHata != null) {
      final gecen = DateTime.now().difference(sonHata);
      if (gecen >= Duration.zero && gecen < _hataBekleme) {
        return _onbellektenVeyaHata(city);
      }
    }

    final ucusAnahtari = force ? forceAnahtar : anahtar;
    final istek = _fetchPrayerTimesInternal(
      city,
      force: force,
      beklenenNesil: istekNesli,
    ).then(
      (v) => _resmiHicriyiKaydetVeDondur(
        v,
        city: city,
        beklenenNesil: istekNesli,
      ),
    );
    _ucanIstekler[ucusAnahtari] = istek;
    _ucanIstekNesilleri[ucusAnahtari] = istekNesli;
    istek
        .then(
          (_) => _sonHatalar.remove(anahtar),
          onError: (_) => _sonHatalar[anahtar] = DateTime.now(),
        )
        .whenComplete(() {
          if (identical(_ucanIstekler[ucusAnahtari], istek)) {
            _ucanIstekler.remove(ucusAnahtari);
            _ucanIstekNesilleri.remove(ucusAnahtari);
          }
        });

    return istek;
  }

  static Future<Map<String, dynamic>> _onbellektenVeyaHata(String city) async {
    final cached = await _getCachedPrayerTimes(city);
    if (cached != null) return cached;
    throw Exception(
      'Vakitler alınamadı. Lütfen internet bağlantınızı kontrol edin.',
    );
  }

  static ({double lat, double lon})? _koordinatCoz(String city) {
    if (!city.contains(',')) return null;
    final parts = city.split(',');
    if (parts.length != 2) return null;
    final lat = double.tryParse(parts[0].trim());
    final lon = double.tryParse(parts[1].trim());
    if (lat == null ||
        lon == null ||
        !lat.isFinite ||
        !lon.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lon < -180 ||
        lon > 180) {
      return null;
    }
    return (lat: lat, lon: lon);
  }

  static bool _diyanetYoluKullanilacakMi(String city) {
    if (_koordinatCoz(city) != null) return false;
    final normalized = _normalize(_cleanCityName(city));
    final diyanetIlceId = diyanetIlceKodlari[normalized];
    final isTurkishCity =
        diyanetIlceId != null || _normalizeTurkiyeSehirleri.contains(normalized);
    return isTurkishCity &&
        diyanetIlceId != null &&
        _varsayilanDiyanetAyariMi();
  }

  static Future<Map<String, dynamic>> _fetchPrayerTimesInternal(
    String city, {
    bool force = false,
    int? beklenenNesil,
  }) async {
    if (!force) {
      final aylikOge = await _aylikOnbellektenBugunuGetir(city);
      if (aylikOge != null) {
        if (aylikOge.yenileGerekli) {
          _aylikArkaPlandaYenile(city);
        }
        return aylikOge.gun;
      }
      if (!_diyanetYoluKullanilacakMi(city) &&
          await _aylikOnbellekVarMi(city)) {
        _aylikArkaPlandaYenile(city);
      }
    }

    final koordinat = _koordinatCoz(city);
    if (koordinat != null) {
      try {
        return await fetchPrayerTimesByCoordinates(
          koordinat.lat,
          koordinat.lon,
          cacheKey: city,
          beklenenNesil: beklenenNesil,
        );
      } catch (e) {
        debugPrint("Koordinat vakitleri alınamadı: $e");
        final cached = await _getCachedPrayerTimes(city);
        if (cached != null) {
          debugPrint(
            "İnternet yok, koordinat önbelleğinden gösteriliyor: $city",
          );
          return cached;
        }
        throw Exception(
          'Vakitler alınamadı. Lütfen internet bağlantınızı kontrol edin.',
        );
      }
    }

    final cleanCity = _cleanCityName(city);
    final normalized = _normalize(cleanCity);

    final int? diyanetIlceId = diyanetIlceKodlari[normalized];
    final bool isTurkishCity =
        diyanetIlceId != null ||
        _normalizeTurkiyeSehirleri.contains(normalized);

    if (isTurkishCity && diyanetIlceId != null) {
      if (_varsayilanDiyanetAyariMi()) {
        try {
          final vakitler = await _fetchDiyanetPrayerTimes(
            diyanetIlceId,
            city: city,
            force: force,
            beklenenNesil: beklenenNesil,
          );
          await _cacheLastPrayerTimes(
            city,
            vakitler,
            beklenenNesil: beklenenNesil,
          );
          return vakitler;
        } catch (e) {
          debugPrint("Diyanet API hatası, Aladhan fallback'e geçiliyor: $e");
        }
      }

      try {
        final vakitler = await _fetchAladhanPrayerTimes(
          cleanCity,
          country: 'Turkey',
        );
        await _cacheLastPrayerTimes(
          city,
          vakitler,
          beklenenNesil: beklenenNesil,
        );
        return vakitler;
      } catch (e) {
        debugPrint("Aladhan API hatası: $e");
      }
    } else {
      final detectedCountry = dunyaUlkeleri[normalized] ?? '';
      try {
        final vakitler = await _fetchAladhanPrayerTimes(
          cleanCity,
          country: detectedCountry,
        );
        await _cacheLastPrayerTimes(
          city,
          vakitler,
          beklenenNesil: beklenenNesil,
        );
        return vakitler;
      } catch (e) {
        debugPrint("Uluslararası Aladhan hatası: $e");
      }
    }

    final cached = await _getCachedPrayerTimes(city);
    if (cached != null) {
      debugPrint("İnternet yok, önbellekten gösteriliyor: $city");
      return cached;
    }

    throw Exception(
      'Vakitler alınamadı. Lütfen internet bağlantınızı kontrol edin.',
    );
  }

  static bool _varsayilanDiyanetAyariMi() =>
      StorageService.hesaplamaYontemi() == 13 &&
      StorageService.mezhep() == 1 &&
      StorageService.yuksekEnlem() == 0;

  static String _aylikOnbellekAnahtari(String city) =>
      '${_normalize(city)}|${_ayarImzasi()}';

  static DateTime? _disktenAylikZamani(
    SharedPreferences prefs, {
    Map<String, dynamic>? atomik,
  }) {
    final atomikMs = atomik?['zaman'];
    if (atomikMs is int && atomikMs > 0) {
      return DateTime.fromMillisecondsSinceEpoch(atomikMs);
    }
    final ms = prefs.getInt('cache_aylik_vakitler_zaman');
    if (ms == null || ms <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  static Future<({Map<String, dynamic> gun, bool yenileGerekli})?>
  _aylikOnbellektenBugunuGetir(String city) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tzName = _kayitliTimezone(city, prefs: prefs);
      final bugunIso = _bugunKisa(
        turkiyeSaati: _turkiyeSehriMi(city),
        timezone: tzName,
      );
      return _aylikOnbellektenBugunuBul(prefs, city, bugunIso: bugunIso);
    } catch (_) {
      return null;
    }
  }

  static Future<bool> _aylikOnbellekVarMi(String city) async {
    if (_aylikOnbellek.containsKey(_aylikOnbellekAnahtari(city))) {
      return true;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      return _readDiskMonthlyCache(prefs, city) != null;
    } catch (_) {
      return false;
    }
  }

  static void _aylikArkaPlandaYenile(String city) {
    final anahtar = _aylikOnbellekAnahtari(city);
    final simdi = DateTime.now();
    final sonDeneme = _sonAylikArkaPlanDenemeleri[anahtar];
    if (sonDeneme != null) {
      final fark = simdi.difference(sonDeneme);
      if (!fark.isNegative && fark < const Duration(minutes: 10)) {
        return;
      }
    }
    _sonAylikArkaPlanDenemeleri[anahtar] = simdi;
    final islem = fetchMonthlyPrayerTimes(
      city,
      force: true,
    ).then<void>((_) {}, onError: (_) {});
    _sonAylikArkaPlanIslemi = islem;
    unawaited(islem);
  }

  static int _kalanGunSayisi(List<Map<String, String>> liste, String bugunIso) {
    final gunler = <String>{};
    for (final gun in liste) {
      final iso = (gun['iso'] ?? '').trim();
      if (iso.isNotEmpty && iso.compareTo(bugunIso) >= 0) {
        gunler.add(iso);
      }
    }
    return gunler.length;
  }

  static List<Map<String, String>> _aylikListeleriBirlestir(
    List<Map<String, String>> mevcut,
    List<Map<String, String>> ek,
  ) {
    final birlesik = <String, Map<String, String>>{};
    void ekle(List<Map<String, String>> kaynak) {
      for (final gun in kaynak) {
        final iso = (gun['iso'] ?? '').trim();
        final anahtar = iso.isNotEmpty ? iso : (gun['tarih'] ?? '').trim();
        if (anahtar.isEmpty) continue;
        birlesik.putIfAbsent(anahtar, () => Map<String, String>.from(gun));
      }
    }

    ekle(mevcut);
    ekle(ek);
    final liste = birlesik.values.toList()
      ..sort((a, b) => (a['iso'] ?? '').compareTo(b['iso'] ?? ''));
    return liste;
  }

  static Future<
    ({
      List<Map<String, String>> aylik,
      String? timezone,
      double? lat,
      double? lon,
    })
  >
  _fetchAladhanSonrakiYil(
    String city, {
    required int yil,
    String? timezone,
  }) async {
    final koordinat = _koordinatCoz(city);
    if (koordinat != null) {
      return _fetchAladhanMonthlyByCoordinates(
        koordinat.lat,
        koordinat.lon,
        timezone: timezone,
        yil: yil,
      );
    }

    final cleanCity = _cleanCityName(city);
    final normalized = _normalize(cleanCity);
    final turkiyeSaati = _turkiyeSehriMi(city);
    final country = turkiyeSaati ? 'Turkey' : (dunyaUlkeleri[normalized] ?? '');
    return _fetchAladhanMonthlyPrayerTimes(
      cleanCity,
      country: country,
      turkiyeSaati: turkiyeSaati,
      timezone: timezone,
      yil: yil,
    );
  }

  static Future<List<Map<String, String>>> _aylikVerisiniTamamla(
    String city,
    List<Map<String, String>> aylik, {
    String? timezone,
    double? lat,
    double? lon,
    bool aladhanSonrakiYilKontrol = true,
    int? beklenenNesil,
  }) async {
    var birlesik = aylik;
    var tz = timezone;
    var kayitLat = lat;
    var kayitLon = lon;
    try {
      final sehirTz = tz ?? _kayitliTimezone(city);
      final sehirSimdi = _sehirSimdi(
        timezone: sehirTz,
        turkiyeSaati: _turkiyeSehriMi(city),
      );
      final bugunIso =
          '${sehirSimdi.year.toString().padLeft(4, '0')}-'
          '${_ikiHane(sehirSimdi.month)}-'
          '${_ikiHane(sehirSimdi.day)}';

      final guncel = birlesik.where((gun) {
        final iso = (gun['iso'] ?? '').trim();
        return iso.isEmpty || iso.compareTo(bugunIso) >= 0;
      }).toList();
      if (guncel.isNotEmpty) {
        birlesik = guncel;
      }

      if (aladhanSonrakiYilKontrol && _kalanGunSayisi(birlesik, bugunIso) < 10) {
        final sonraki = await _fetchAladhanSonrakiYil(
          city,
          yil: sehirSimdi.year + 1,
          timezone: sehirTz,
        );
        if (sonraki.aylik.isNotEmpty) {
          birlesik = _aylikListeleriBirlestir(birlesik, sonraki.aylik);
          tz ??= sonraki.timezone;
          if (kayitLat == null || kayitLon == null) {
            kayitLat = sonraki.lat;
            kayitLon = sonraki.lon;
          }
        }
      }
    } catch (e) {
      debugPrint('Sonraki yıl vakitleri alınamadı, mevcut veri korunuyor: $e');
    }
    await _cacheMonthlyPrayerTimes(
      city,
      birlesik,
      timezone: tz,
      lat: kayitLat,
      lon: kayitLon,
      beklenenNesil: beklenenNesil,
    );
    return birlesik;
  }

  static String _ikiHane(int deger) => deger.toString().padLeft(2, '0');

  static final RegExp _temizSaatRegex = RegExp(r'(\d{1,2}):(\d{2})');

  static String _temizSaat(dynamic deger) {
    final metin = deger?.toString().trim() ?? '';
    if (metin.isEmpty) return '';
    final eslesme = _temizSaatRegex.firstMatch(metin);
    if (eslesme == null) return '';
    final saat = int.tryParse(eslesme.group(1)!);
    final dakika = int.tryParse(eslesme.group(2)!);
    if (saat == null ||
        dakika == null ||
        saat < 0 ||
        saat > 23 ||
        dakika < 0 ||
        dakika > 59) {
      return '';
    }
    return '${_ikiHane(saat)}:${_ikiHane(dakika)}';
  }

  static final RegExp _dmyRegex = RegExp(r'^(\d{1,2})\.(\d{1,2})\.(\d{4})$');
  static final RegExp _dmyTireRegex = RegExp(r'^(\d{1,2})-(\d{1,2})-(\d{4})$');
  static final RegExp _ymdRegex = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})');

  static ({String tarih, String iso}) _tarihCiftiniCoz(
    String? kisa,
    String? iso,
  ) {
    final kisaTrim = kisa?.trim() ?? '';
    final isoTrim = iso?.trim() ?? '';

    String? normTarih;
    String? normIso;

    final mIsoYmd = _ymdRegex.firstMatch(isoTrim);
    if (mIsoYmd != null) {
      final y = mIsoYmd.group(1)!;
      final m = _ikiHane(int.parse(mIsoYmd.group(2)!));
      final d = _ikiHane(int.parse(mIsoYmd.group(3)!));
      normIso = '$y-$m-$d';
      normTarih = '$d.$m.$y';
    }

    final mKisaDmy = _dmyRegex.firstMatch(kisaTrim);
    if (mKisaDmy != null) {
      final d = _ikiHane(int.parse(mKisaDmy.group(1)!));
      final m = _ikiHane(int.parse(mKisaDmy.group(2)!));
      final y = mKisaDmy.group(3)!;
      normTarih ??= '$d.$m.$y';
      normIso ??= '$y-$m-$d';
    }

    if (normIso == null) {
      final mIsoDmy = _dmyRegex.firstMatch(isoTrim);
      if (mIsoDmy != null) {
        final d = _ikiHane(int.parse(mIsoDmy.group(1)!));
        final m = _ikiHane(int.parse(mIsoDmy.group(2)!));
        final y = mIsoDmy.group(3)!;
        normTarih ??= '$d.$m.$y';
        normIso = '$y-$m-$d';
      }
    }

    if (normTarih == null) {
      final mKisaYmd = _ymdRegex.firstMatch(kisaTrim);
      if (mKisaYmd != null) {
        final y = mKisaYmd.group(1)!;
        final m = _ikiHane(int.parse(mKisaYmd.group(2)!));
        final d = _ikiHane(int.parse(mKisaYmd.group(3)!));
        normTarih = '$d.$m.$y';
        normIso ??= '$y-$m-$d';
      }
    }

    return (tarih: normTarih ?? kisaTrim, iso: normIso ?? isoTrim);
  }

  static String _isoToTarih(String iso) {
    final m = _ymdRegex.firstMatch(iso.trim());
    if (m == null) return iso;
    final y = m.group(1)!;
    final ay = _ikiHane(int.parse(m.group(2)!));
    final gun = _ikiHane(int.parse(m.group(3)!));
    return '$gun.$ay.$y';
  }

  static List<Map<String, String>> _listeKopyala(
    List<Map<String, String>> kaynak,
  ) => [for (final oge in kaynak) Map<String, String>.from(oge)];

  static bool _aylikListeGecerliMi(
    List<Map<String, String>> liste,
    String city, {
    String? timezone,
    SharedPreferences? prefs,
  }) {
    if (liste.isEmpty) return false;
    final tzName = timezone ?? _kayitliTimezone(city, prefs: prefs);
    final bugunIso = _bugunKisa(
      turkiyeSaati: _turkiyeSehriMi(city),
      timezone: tzName,
    );
    return liste.any((gun) => (gun['iso'] ?? '').compareTo(bugunIso) >= 0);
  }

  static Future<List<Map<String, String>>> fetchMonthlyPrayerTimes(
    String city, {
    bool force = false,
  }) {
    if (city.trim().isEmpty || city == StorageService.varsayilanSehir) {
      return Future.value(const []);
    }
    final memKey = _aylikOnbellekAnahtari(city);
    final normSehir = _normalize(city);
    final int istekNesli;
    if (_aktifSehirAnahtari.isEmpty) {
      _aktifSehirIsaretle(city);
      istekNesli = _aktifSehirNesli;
    } else if (_aktifSehirAnahtari == normSehir) {
      istekNesli = _aktifSehirNesli;
    } else {
      istekNesli = -1;
    }

    if (!force) {
      final mem = _aylikOnbellek[memKey];
      if (mem != null &&
          _aylikListeGecerliMi(mem.aylik, city, timezone: mem.timezone)) {
        return Future.value(
          _gecmisGunleriAyikla(mem.aylik, city, timezone: mem.timezone),
        );
      }
      final forceKey = '$memKey|force';
      final ucanForce = _ucanAylikIstekler[forceKey];
      if (ucanForce != null &&
          _ucanAylikIstekNesilleri[forceKey] == istekNesli) {
        return ucanForce.then(_listeKopyala);
      }
      final ucan = _ucanAylikIstekler[memKey];
      if (ucan != null && _ucanAylikIstekNesilleri[memKey] == istekNesli) {
        return ucan.then(_listeKopyala);
      }
    } else {
      final forceKey = '$memKey|force';
      final ucanForce = _ucanAylikIstekler[forceKey];
      if (ucanForce != null &&
          _ucanAylikIstekNesilleri[forceKey] == istekNesli) {
        return ucanForce.then(_listeKopyala);
      }
    }

    final ucusAnahtari = force ? '$memKey|force' : memKey;
    final istek = _fetchMonthlyPrayerTimesInternal(
      city,
      memKey: memKey,
      force: force,
      beklenenNesil: istekNesli,
    );
    _ucanAylikIstekler[ucusAnahtari] = istek;
    _ucanAylikIstekNesilleri[ucusAnahtari] = istekNesli;
    istek.then<void>((_) {}, onError: (_) {}).whenComplete(() {
      if (identical(_ucanAylikIstekler[ucusAnahtari], istek)) {
        _ucanAylikIstekler.remove(ucusAnahtari);
        _ucanAylikIstekNesilleri.remove(ucusAnahtari);
      }
    });
    return istek.then(_listeKopyala);
  }

  static Future<List<Map<String, String>>> _fetchMonthlyPrayerTimesInternal(
    String city, {
    required String memKey,
    required bool force,
    int? beklenenNesil,
  }) async {
    SharedPreferences? prefs;
    if (!force) {
      prefs = await SharedPreferences.getInstance();
      final atomik = _readDiskMonthlyAtomik(prefs, city);
      final disk = _readDiskMonthlyCache(prefs, city, atomik: atomik);
      if (disk != null && _aylikListeGecerliMi(disk, city, prefs: prefs)) {
        final diskTz =
            atomik?['timezone']?.toString().trim() ??
            prefs.getString('cache_aylik_vakitler_timezone');
        final efektifTz = _turkiyeSehriMi(city) ? 'Europe/Istanbul' : diskTz;
        final diskKoord = _atomikKoordinatOku(atomik);
        _aylikOnbellek[memKey] = (
          aylik: _listeKopyala(disk),
          timezone: efektifTz,
          lat: diskKoord?.lat,
          lon: diskKoord?.lon,
        );
        _aylikOnbellekZamani[memKey] =
            _disktenAylikZamani(prefs, atomik: atomik) ?? DateTime.now();
        return _gecmisGunleriAyikla(
          disk,
          city,
          timezone: efektifTz,
          prefs: prefs,
        );
      }
    }

    String? cachedTz = _kayitliTimezone(city, prefs: prefs);
    if (cachedTz == null && prefs == null) {
      try {
        prefs = await SharedPreferences.getInstance();
        cachedTz = _kayitliTimezone(city, prefs: prefs);
      } catch (_) {}
    }

    final koordinat = _koordinatCoz(city);
    if (koordinat != null) {
      try {
        final sonuc = await _fetchAladhanMonthlyByCoordinates(
          koordinat.lat,
          koordinat.lon,
          timezone: cachedTz,
        );
        return _aylikVerisiniTamamla(
          city,
          sonuc.aylik,
          timezone: sonuc.timezone,
          lat: sonuc.lat ?? koordinat.lat,
          lon: sonuc.lon ?? koordinat.lon,
          beklenenNesil: beklenenNesil,
        );
      } catch (e) {
        debugPrint("Aylık koordinat vakitleri alınamadı: $e");
        return _aylikHataYedegi(city);
      }
    }

    final cleanCity = _cleanCityName(city);
    final normalized = _normalize(cleanCity);
    final int? diyanetIlceId = diyanetIlceKodlari[normalized];
    final bool isTurkishCity =
        diyanetIlceId != null ||
        _normalizeTurkiyeSehirleri.contains(normalized);

    if (isTurkishCity && diyanetIlceId != null && _varsayilanDiyanetAyariMi()) {
      try {
        final veri = await _fetchDiyanetVerisi(diyanetIlceId, force: force);
        return _aylikVerisiniTamamla(
          city,
          veri.aylik,
          timezone: 'Europe/Istanbul',
          aladhanSonrakiYilKontrol: false,
          beklenenNesil: beklenenNesil,
        );
      } catch (e) {
        debugPrint("Aylık Diyanet API hatası, Aladhan'a geçiliyor: $e");
      }
    }

    final detectedCountry = isTurkishCity
        ? 'Turkey'
        : (dunyaUlkeleri[normalized] ?? '');
    try {
      final sonuc = await _fetchAladhanMonthlyPrayerTimes(
        cleanCity,
        country: detectedCountry,
        turkiyeSaati: isTurkishCity,
        timezone: cachedTz,
      );
      return _aylikVerisiniTamamla(
        city,
        sonuc.aylik,
        timezone: sonuc.timezone,
        lat: sonuc.lat,
        lon: sonuc.lon,
        beklenenNesil: beklenenNesil,
      );
    } catch (e) {
      debugPrint("Aylık Aladhan API hatası: $e");
    }

    return _aylikHataYedegi(city);
  }

  static Future<List<Map<String, String>>> _aylikHataYedegi(String city) async {
    final mem = _aylikOnbellek[_aylikOnbellekAnahtari(city)];
    if (mem != null &&
        _aylikListeGecerliMi(mem.aylik, city, timezone: mem.timezone)) {
      return _gecmisGunleriAyikla(mem.aylik, city, timezone: mem.timezone);
    }
    final prefs = await SharedPreferences.getInstance();
    final disk = _readDiskMonthlyCache(prefs, city);
    if (disk != null && _aylikListeGecerliMi(disk, city, prefs: prefs)) {
      return _gecmisGunleriAyikla(disk, city, prefs: prefs);
    }

    final tekGun = await _getCachedPrayerTimes(city);
    if (tekGun != null) {
      final tekGunTz = tekGun['_timezone']?.toString().trim();
      final tzName = (tekGunTz != null && tekGunTz.isNotEmpty)
          ? tekGunTz
          : _kayitliTimezone(city, prefs: prefs);
      final bugunIso = _bugunKisa(
        turkiyeSaati: _turkiyeSehriMi(city),
        timezone: tzName,
      );
      return [
        {
          'tarih': _isoToTarih(bugunIso),
          'iso': bugunIso,
          'hicri': (tekGun['hicri'] ?? '').toString(),
          'imsak': _temizSaat(tekGun['imsak'] ?? tekGun['Fajr']),
          'gunes': _temizSaat(tekGun['gunes'] ?? tekGun['Sunrise']),
          'ogle': _temizSaat(tekGun['ogle'] ?? tekGun['Dhuhr']),
          'ikindi': _temizSaat(tekGun['ikindi'] ?? tekGun['Asr']),
          'aksam': _temizSaat(tekGun['aksam'] ?? tekGun['Maghrib']),
          'yatsi': _temizSaat(tekGun['yatsi'] ?? tekGun['Isha']),
        },
      ];
    }

    throw Exception(
      'Vakitler alınamadı. Lütfen internet bağlantınızı kontrol edin.',
    );
  }

  static bool _gecerliDiyanetOgesi(Map<String, dynamic> item) {
    const gerekliAlanlar = [
      'Imsak',
      'Gunes',
      'Ogle',
      'Ikindi',
      'Aksam',
      'Yatsi',
    ];
    return gerekliAlanlar.every((alan) {
      final deger = item[alan];
      return deger is String && deger.trim().isNotEmpty;
    });
  }

  static Map<String, String> _diyanetOgesiniNormalizeEt(
    Map<String, dynamic> item,
  ) {
    final tarihler = _tarihCiftiniCoz(
      item['MiladiTarihKisa']?.toString(),
      item['MiladiTarihKisaIso8601']?.toString() ??
          item['MiladiTarihUzunIso8601']?.toString(),
    );
    return {
      'tarih': tarihler.tarih,
      'iso': tarihler.iso,
      'imsak': _temizSaat(item['Imsak']),
      'gunes': _temizSaat(item['Gunes']),
      'ogle': _temizSaat(item['Ogle']),
      'ikindi': _temizSaat(item['Ikindi']),
      'aksam': _temizSaat(item['Aksam']),
      'yatsi': _temizSaat(item['Yatsi']),
      'hicri': _diyanetHicriTarihi(item),
    };
  }

  static String _diyanetHicriTarihi(Map<String, dynamic> item) {
    final kisa = (item['HicriTarihKisa'] ?? '').toString().trim();
    final kisaEslesme = RegExp(
      r'^(\d{1,2})[.\/-](\d{1,2})[.\/-](\d{4})$',
    ).firstMatch(kisa);
    if (kisaEslesme != null) {
      return _hicriMetni(
        int.tryParse(kisaEslesme.group(1)!),
        int.tryParse(kisaEslesme.group(2)!),
        int.tryParse(kisaEslesme.group(3)!),
      );
    }

    for (final anahtar in ['HicriTarihKisaIso8601', 'HicriTarihUzunIso8601']) {
      final iso = (item[anahtar] ?? '').toString().trim();
      final isoEslesme = RegExp(
        r'^(\d{4})-(\d{1,2})-(\d{1,2})',
      ).firstMatch(iso);
      if (isoEslesme != null) {
        return _hicriMetni(
          int.tryParse(isoEslesme.group(3)!),
          int.tryParse(isoEslesme.group(2)!),
          int.tryParse(isoEslesme.group(1)!),
        );
      }
    }
    return '';
  }

  static String _imsakiyemHicriTarihi(Map<String, dynamic> item) {
    final ham = item['hijri_date'];
    if (ham is Map) {
      return _hicriMetni(
        _sayiCoz(ham['day']),
        _sayiCoz(ham['month']),
        _sayiCoz(ham['year']),
      );
    }
    return '';
  }

  static int? _sayiCoz(dynamic deger) {
    if (deger is num) return deger.toInt();
    return int.tryParse(deger?.toString().trim() ?? '');
  }

  static String _hicriMetni(int? gun, int? ay, int? yil) {
    if (gun == null || ay == null || yil == null) return '';
    if (gun < 1 || gun > 30 || ay < 1 || ay > 12) return '';
    if (yil < 1300 || yil > 1600) return '';
    return '$gun.$ay.$yil';
  }

  static Future<Map<String, dynamic>> _resmiHicriyiKaydetVeDondur(
    Map<String, dynamic> vakitler, {
    String? city,
    int? beklenenNesil,
  }) async {
    if (beklenenNesil != null && beklenenNesil != _aktifSehirNesli) {
      return vakitler;
    }
    try {
      final hicri = (vakitler['hicri'] ?? '').toString().trim();
      final iso = (vakitler['iso'] ?? '').toString().trim();
      if (hicri.isNotEmpty && iso.length == 10) {
        final parca = hicri.split('.');
        if (parca.length == 3) {
          await StorageService.saveResmiHicri(
            iso: iso,
            gun: int.tryParse(parca[0]) ?? 0,
            ay: int.tryParse(parca[1]) ?? 0,
            yil: int.tryParse(parca[2]) ?? 0,
            sehir: city,
          );
        }
      }
    } catch (_) {}
    return vakitler;
  }

  static Map<String, dynamic> _aylikOgedenGunlukHarita(
    Map<String, String> gun, {
    String? timezone,
    double? lat,
    double? lon,
  }) {
    return {
      'tarih': gun['tarih'] ?? '',
      'iso': gun['iso'] ?? '',
      'hicri': gun['hicri'] ?? '',
      'Fajr': gun['imsak'] ?? '',
      'Sunrise': gun['gunes'] ?? '',
      'Dhuhr': gun['ogle'] ?? '',
      'Asr': gun['ikindi'] ?? '',
      'Maghrib': gun['aksam'] ?? '',
      'Isha': gun['yatsi'] ?? '',
      'imsak': gun['imsak'] ?? '',
      'gunes': gun['gunes'] ?? '',
      'ogle': gun['ogle'] ?? '',
      'ikindi': gun['ikindi'] ?? '',
      'aksam': gun['aksam'] ?? '',
      'yatsi': gun['yatsi'] ?? '',
      if (timezone != null && timezone.isNotEmpty) '_timezone': timezone,
      if (lat != null && lon != null) '_lat': lat,
      if (lat != null && lon != null) '_lon': lon,
    };
  }

  static Future<Map<String, dynamic>> _fetchDiyanetPrayerTimes(
    int ilceId, {
    String? city,
    bool force = false,
    int? beklenenNesil,
  }) async {
    final veri = await _fetchDiyanetVerisi(ilceId, force: force);
    if (city != null && veri.aylik.isNotEmpty) {
      await _cacheMonthlyPrayerTimes(
        city,
        veri.aylik,
        timezone: 'Europe/Istanbul',
        beklenenNesil: beklenenNesil,
      );
    }
    return veri.bugun;
  }

  static final RegExp _saatFormatiRegex = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

  static bool _gecerliSaatMi(String saat) =>
      _saatFormatiRegex.hasMatch(saat.trim());

  static bool _tumVakitlerGecerliMi(Map<String, String> gun) {
    const alanlar = ['imsak', 'gunes', 'ogle', 'ikindi', 'aksam', 'yatsi'];
    return alanlar.every((alan) => _gecerliSaatMi(gun[alan] ?? ''));
  }

  static bool _saglayiciBeklemedeMi(String saglayici) {
    final bitis = _saglayiciBekleme[saglayici];
    if (bitis == null) return false;
    if (DateTime.now().isBefore(bitis)) return true;
    _saglayiciBekleme.remove(saglayici);
    return false;
  }

  static Future<Uint8List> _sinirliStreamOku(
    http.StreamedResponse yanit, {
    required int maksBoyut,
    required Duration toplamZamanAsimi,
    required Exception Function() boyutHatasi,
  }) {
    final icerikUzunlugu = yanit.contentLength;
    if (icerikUzunlugu != null && icerikUzunlugu > maksBoyut) {
      unawaited(yanit.stream.drain<void>().catchError((Object _) {}));
      return Future<Uint8List>.error(boyutHatasi());
    }
    final builder = BytesBuilder(copy: false);
    var toplam = 0;
    final tamamlayici = Completer<Uint8List>();
    StreamSubscription<List<int>>? abonelik;
    Timer? zamanlayici;

    void bitirHata(Object hata, [StackTrace? iz]) {
      if (tamamlayici.isCompleted) return;
      zamanlayici?.cancel();
      tamamlayici.completeError(hata, iz);
      final aktif = abonelik;
      if (aktif != null) {
        unawaited(aktif.cancel().catchError((Object _) {}));
      }
    }

    zamanlayici = Timer(toplamZamanAsimi, () {
      bitirHata(TimeoutException('Yanıt zaman aşımına uğradı'));
    });

    abonelik = yanit.stream.listen(
      (parca) {
        if (tamamlayici.isCompleted) return;
        toplam += parca.length;
        if (toplam > maksBoyut) {
          bitirHata(boyutHatasi());
          return;
        }
        builder.add(parca);
      },
      onError: (Object hata, StackTrace iz) => bitirHata(hata, iz),
      onDone: () {
        if (tamamlayici.isCompleted) return;
        zamanlayici?.cancel();
        tamamlayici.complete(builder.takeBytes());
      },
      cancelOnError: true,
    );

    return tamamlayici.future;
  }

  static Future<http.Response> _sinirliJsonGetGonder(
    String url, {
    Map<String, String>? headers,
    required Duration timeout,
    int maksBoyut = _maksimumJsonYanitBoyut,
  }) async {
    final sonZaman = DateTime.now().add(timeout);
    final istek = http.Request('GET', Uri.parse(url));
    if (headers != null) {
      istek.headers.addAll(headers);
    }
    final streamed = await httpClient.send(istek).timeout(timeout);
    final kalan = sonZaman.difference(DateTime.now());
    if (kalan <= Duration.zero) {
      unawaited(streamed.stream.drain<void>().catchError((Object _) {}));
      throw TimeoutException('Yanıt zaman aşımına uğradı');
    }
    final bytes = await _sinirliStreamOku(
      streamed,
      maksBoyut: maksBoyut,
      toplamZamanAsimi: kalan,
      boyutHatasi: () =>
          const FormatException('API yanıt boyutu sınırı aşıldı'),
    );
    return http.Response.bytes(
      bytes,
      streamed.statusCode,
      headers: streamed.headers,
      request: streamed.request,
      reasonPhrase: streamed.reasonPhrase,
      isRedirect: streamed.isRedirect,
      persistentConnection: streamed.persistentConnection,
    );
  }

  static dynamic _jsonYanitCoz(http.Response response) =>
      json.decode(utf8.decode(response.bodyBytes, allowMalformed: true));

  static int _retryAfterSaniyeCoz(String? ham) {
    final temiz = ham?.trim() ?? '';
    if (temiz.isEmpty) return 300;
    final saniye = int.tryParse(temiz);
    if (saniye != null) {
      return saniye > 0 ? saniye.clamp(1, 3600) : 300;
    }
    try {
      final tarih = HttpDate.parse(temiz);
      final fark = tarih.difference(DateTime.now().toUtc()).inSeconds;
      if (fark > 0) return fark.clamp(1, 3600);
    } catch (_) {}
    return 300;
  }

  static void _saglayici429Kaydet(String saglayici, http.Response response) {
    final beklemeSaniye = _retryAfterSaniyeCoz(
      response.headers['retry-after'],
    );
    _saglayiciBekleme[saglayici] = DateTime.now().add(
      Duration(seconds: beklemeSaniye),
    );
  }

  static Future<http.Response> _aladhanIstekGonder(
    String url, {
    required Duration timeout,
  }) async {
    if (_saglayiciBeklemedeMi('aladhan')) {
      throw Exception('Aladhan bekleme süresinde');
    }
    final response = await _sinirliJsonGetGonder(
      url,
      timeout: timeout,
      headers: const {'Accept': 'application/json'},
    );
    if (response.statusCode == 429) {
      _saglayici429Kaydet('aladhan', response);
      throw Exception('Aladhan hız sınırı (429)');
    }
    return response;
  }

  static Future<http.Response> _diyanetIstekGonder(
    String saglayici,
    String url, {
    required Duration timeout,
  }) async {
    if (_saglayiciBeklemedeMi(saglayici)) {
      throw Exception('$saglayici bekleme süresinde');
    }
    final response = await _sinirliJsonGetGonder(
      url,
      timeout: timeout,
      headers: const {
        'User-Agent':
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Zikirmatik/1.0',
        'Accept': 'application/json',
      },
    );
    if (response.statusCode == 429) {
      _saglayici429Kaydet(saglayici, response);
      throw Exception('$saglayici hız sınırı (429)');
    }
    if (response.statusCode != 200) {
      throw Exception('$saglayici HTTP ${response.statusCode}');
    }
    return response;
  }

  static List<Map<String, String>> _diyanetListeVerisiniAyristir(
    dynamic decoded, {
    required String bugunIso,
    required String saglayiciAdi,
  }) {
    if (decoded is! List || decoded.isEmpty) {
      throw Exception('$saglayiciAdi servisi boş yanıt döndü');
    }
    final aylik = <Map<String, String>>[];
    for (final raw in decoded) {
      if (raw is! Map) continue;
      final item = Map<String, dynamic>.from(raw);
      if (!_gecerliDiyanetOgesi(item)) continue;
      final norm = _diyanetOgesiniNormalizeEt(item);
      if (!_tumVakitlerGecerliMi(norm)) continue;
      final iso = (norm['iso'] ?? '').trim();
      if (iso.isNotEmpty && iso.compareTo(bugunIso) < 0) continue;
      aylik.add(norm);
    }
    if (aylik.isEmpty) {
      throw Exception('$saglayiciAdi yanıtında geçerli vakit bulunamadı');
    }
    return aylik;
  }

  static Future<List<Map<String, String>>> _fetchImsakiyemVerisi(
    int ilceId, {
    required String bugunIso,
  }) async {
    final response = await _diyanetIstekGonder(
      'imsakiyem',
      'https://ezanvakti.imsakiyem.com/api/prayer-times/$ilceId/yearly',
      timeout: const Duration(seconds: 12),
    );
    final decoded = _jsonYanitCoz(response);
    if (decoded is! Map ||
        (decoded.containsKey('success') && decoded['success'] != true)) {
      throw Exception('imsakiyem yanıtı geçersiz');
    }
    final data = decoded['data'];
    if (data is! List || data.isEmpty) {
      throw Exception('imsakiyem veri listesi boş');
    }

    final aylik = <Map<String, String>>[];
    for (final raw in data) {
      if (raw is! Map) continue;
      final item = Map<String, dynamic>.from(raw);
      final rawDate = item['date']?.toString().trim() ?? '';
      final hamTarih = rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate;
      final m = _ymdRegex.firstMatch(hamTarih);
      if (m == null) continue;
      final y = m.group(1)!;
      final ayNum = int.tryParse(m.group(2)!);
      final gunNum = int.tryParse(m.group(3)!);
      final yNum = int.tryParse(y);
      if (yNum == null ||
          ayNum == null ||
          gunNum == null ||
          ayNum < 1 ||
          ayNum > 12 ||
          gunNum < 1 ||
          gunNum > 31) {
        continue;
      }
      final kontrol = DateTime.utc(yNum, ayNum, gunNum);
      if (kontrol.year != yNum ||
          kontrol.month != ayNum ||
          kontrol.day != gunNum) {
        continue;
      }
      final ay = _ikiHane(ayNum);
      final gun = _ikiHane(gunNum);
      final iso = '$y-$ay-$gun';
      if (iso.compareTo(bugunIso) < 0) continue;

      final timesRaw = item['times'];
      if (timesRaw is! Map) continue;
      final times = Map<String, dynamic>.from(timesRaw);

      final gunHaritasi = <String, String>{
        'tarih': '$gun.$ay.$y',
        'iso': iso,
        'imsak': _temizSaat(times['imsak']),
        'gunes': _temizSaat(times['gunes']),
        'ogle': _temizSaat(times['ogle']),
        'ikindi': _temizSaat(times['ikindi']),
        'aksam': _temizSaat(times['aksam']),
        'yatsi': _temizSaat(times['yatsi']),
        'hicri': _imsakiyemHicriTarihi(item),
      };
      if (!_tumVakitlerGecerliMi(gunHaritasi)) continue;
      aylik.add(gunHaritasi);
    }

    if (aylik.isEmpty) {
      throw Exception('imsakiyem yanıtında geçerli vakit bulunamadı');
    }
    aylik.sort((a, b) => (a['iso'] ?? '').compareTo(b['iso'] ?? ''));
    return aylik;
  }

  static Future<List<Map<String, String>>> _fetchEmushafVerisi(
    int ilceId, {
    required String bugunIso,
  }) async {
    final response = await _diyanetIstekGonder(
      'emushaf',
      'https://ezanvakti.emushaf.net/vakitler/$ilceId',
      timeout: const Duration(seconds: 5),
    );
    return _diyanetListeVerisiniAyristir(
      _jsonYanitCoz(response),
      bugunIso: bugunIso,
      saglayiciAdi: 'emushaf',
    );
  }

  static Future<List<Map<String, String>>> _fetchMtopalVerisi(
    int ilceId, {
    required String bugunIso,
  }) async {
    final response = await _diyanetIstekGonder(
      'mtopal',
      'https://namazvakti.mtopal.dev/vakitler/$ilceId',
      timeout: const Duration(seconds: 4),
    );
    return _diyanetListeVerisiniAyristir(
      _jsonYanitCoz(response),
      bugunIso: bugunIso,
      saglayiciAdi: 'mtopal',
    );
  }

  static Map<String, String>? _bugunuListedeBul(
    List<Map<String, String>> aylik,
    String bugunTarih,
    String bugunIso,
  ) {
    for (final item in aylik) {
      if (item['tarih'] == bugunTarih || item['iso'] == bugunIso) {
        return item;
      }
    }
    return null;
  }

  static final RegExp _paketDosyaAdiRegex = RegExp(
    r'^tr_(\d{4})\.json\.gz(?:\.tmp)?$',
  );
  static const Duration _paketHataBeklemeSuresi = Duration(minutes: 10);
  static const Duration _maksimumPaketBekleme = Duration(hours: 6);

  static Duration _paketHataBeklemeSuresiHesapla(int yil) {
    final deneme = _paketHataSayilari[yil] ?? 1;
    final carpan = 1 << (deneme - 1).clamp(0, 6);
    final sure = _paketHataBeklemeSuresi * carpan;
    return sure > _maksimumPaketBekleme ? _maksimumPaketBekleme : sure;
  }

  static bool _gecerliPaketYili(int yil) => yil >= 2020 && yil <= 2100;

  static bool _sembolikBagMi(String yol) {
    try {
      return FileSystemEntity.typeSync(yol, followLinks: false) ==
          FileSystemEntityType.link;
    } catch (_) {
      return false;
    }
  }

  static String _vakitPaketiUrl(int yil) =>
      'https://github.com/yunsemrd/Zikirmatik/releases/download/vakit-data/tr_$yil.json.gz';

  static Future<Directory?> _paketDiziniGetir() async {
    try {
      return await (debugPaketDiziniGetir?.call() ??
          getApplicationSupportDirectory());
    } catch (_) {
      return null;
    }
  }

  static Future<void> _eskiYilPaketleriniTemizle(
    Directory dir,
    int aktifYil,
  ) async {
    try {
      await for (final varlik in dir.list(followLinks: false)) {
        if (varlik is! File) continue;
        final ad = varlik.uri.pathSegments.isEmpty
            ? ''
            : varlik.uri.pathSegments.last;
        final eslesme = _paketDosyaAdiRegex.firstMatch(ad);
        if (eslesme == null) continue;
        final dosyaYili = int.tryParse(eslesme.group(1)!);
        if (dosyaYili != null && dosyaYili < aktifYil) {
          try {
            await varlik.delete();
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  static Future<({bool bulundu, List<Map<String, String>>? gunler})>
  _yerelPakettenOku(
    int ilceId, {
    required int yil,
    required String bugunIso,
    required bool eskiYillariTemizle,
  }) async {
    if (!_gecerliPaketYili(yil)) return (bulundu: false, gunler: null);
    final dir = await _paketDiziniGetir();
    if (dir == null) return (bulundu: false, gunler: null);
    final dosya = File('${dir.path}${Platform.pathSeparator}tr_$yil.json.gz');
    if (_sembolikBagMi(dosya.path) || !dosya.existsSync()) {
      return (bulundu: false, gunler: null);
    }

    try {
      final uzunluk = await dosya.length();
      if (uzunluk > _maksimumPaketSikistirilmisBoyut) {
        throw const FormatException('Vakit paketi boyutu sınırı aşıldı');
      }
      final bytes = await dosya.readAsBytes();
      final sonuc = await Isolate.run(
        () => _trVakitPaketiniCozVeFiltrele((
          bytes: bytes,
          beklenenYil: yil,
          ilceIdStr: ilceId.toString(),
          bugunIso: bugunIso,
        )),
      );
      if (sonuc.gunler == null) {
        return (bulundu: true, gunler: null);
      }
      if (eskiYillariTemizle) {
        await _eskiYilPaketleriniTemizle(dir, yil);
      }
      return (bulundu: true, gunler: sonuc.gunler);
    } catch (e) {
      debugPrint('Bozuk yerel vakit paketi siliniyor (tr_$yil.json.gz): $e');
      try {
        if (!_sembolikBagMi(dosya.path)) {
          await dosya.delete();
        }
      } catch (_) {}
      return (bulundu: false, gunler: null);
    }
  }

  static Future<
    ({
      Uint8List bytes,
      int dogrulamaIlceId,
      String bugunIso,
      List<Map<String, String>>? gunler,
    })
  >
  _paketIndirVeKaydet(
    int yil, {
    required int dogrulamaIlceId,
    required String bugunIso,
    required bool eskiYillariTemizle,
  }) async {
    if (!_gecerliPaketYili(yil)) {
      throw const FormatException('Geçersiz vakit paketi yılı');
    }
    final sonZaman = DateTime.now().add(const Duration(seconds: 7));
    final istek = http.Request('GET', Uri.parse(_vakitPaketiUrl(yil)))
      ..headers.addAll(const {
        'User-Agent': 'Zikirmatik/1.0',
        'Accept': 'application/octet-stream',
      });
    final streamed = await httpClient
        .send(istek)
        .timeout(const Duration(seconds: 7));
    if (streamed.statusCode != 200) {
      unawaited(streamed.stream.drain<void>().catchError((Object _) {}));
      throw Exception('Vakit paketi HTTP ${streamed.statusCode}');
    }
    final kalan = sonZaman.difference(DateTime.now());
    if (kalan <= Duration.zero) {
      unawaited(streamed.stream.drain<void>().catchError((Object _) {}));
      throw TimeoutException('Vakit paketi indirme zaman aşımı');
    }
    final bytes = await _sinirliStreamOku(
      streamed,
      maksBoyut: _maksimumPaketSikistirilmisBoyut,
      toplamZamanAsimi: kalan,
      boyutHatasi: () => Exception('Vakit paketi boyutu beklenenden büyük'),
    );
    if (bytes.isEmpty) {
      throw Exception('Vakit paketi HTTP ${streamed.statusCode}');
    }

    final dogrulama = await Isolate.run(
      () => _trVakitPaketiniCozVeFiltrele((
        bytes: bytes,
        beklenenYil: yil,
        ilceIdStr: dogrulamaIlceId.toString(),
        bugunIso: bugunIso,
      )),
    );

    final dir = await _paketDiziniGetir();
    if (dir == null) {
      return (
        bytes: bytes,
        dogrulamaIlceId: dogrulamaIlceId,
        bugunIso: bugunIso,
        gunler: dogrulama.gunler,
      );
    }

    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final hedef = File('${dir.path}${Platform.pathSeparator}tr_$yil.json.gz');
    final gecici = File(
      '${dir.path}${Platform.pathSeparator}tr_$yil.json.gz.tmp',
    );
    if (_sembolikBagMi(hedef.path) || _sembolikBagMi(gecici.path)) {
      throw const FileSystemException('Geçersiz vakit paketi yolu');
    }

    try {
      await gecici.writeAsBytes(bytes, flush: true);
      try {
        await gecici.rename(hedef.path);
      } on FileSystemException {
        if (!_sembolikBagMi(hedef.path) && await hedef.exists()) {
          await hedef.delete();
        }
        await gecici.rename(hedef.path);
      }
      if (eskiYillariTemizle) {
        await _eskiYilPaketleriniTemizle(dir, yil);
      }
      return (
        bytes: bytes,
        dogrulamaIlceId: dogrulamaIlceId,
        bugunIso: bugunIso,
        gunler: dogrulama.gunler,
      );
    } catch (e) {
      try {
        if (!_sembolikBagMi(gecici.path) && await gecici.exists()) {
          await gecici.delete();
        }
      } catch (_) {}
      rethrow;
    }
  }

  static Future<List<Map<String, String>>?> _githubPakettenOku(
    int ilceId, {
    required int yil,
    required String bugunIso,
    required bool force,
    required bool eskiYillariTemizle,
  }) async {
    if (!_gecerliPaketYili(yil)) {
      throw const FormatException('Geçersiz vakit paketi yılı');
    }
    if (!force) {
      final sonHata = _paketHataBekleme[yil];
      if (sonHata != null) {
        final gecen = DateTime.now().difference(sonHata);
        if (gecen >= Duration.zero &&
            gecen < _paketHataBeklemeSuresiHesapla(yil)) {
          throw Exception('Vakit paketi bekleme süresinde');
        }
        _paketHataBekleme.remove(yil);
      }
    }

    final mevcutIndirme = _ucanPaketIndirmeleri[yil];
    final ({
      Uint8List bytes,
      int dogrulamaIlceId,
      String bugunIso,
      List<Map<String, String>>? gunler,
    })
    indirilen;
    if (mevcutIndirme != null) {
      indirilen = await mevcutIndirme;
    } else {
      final istek = _paketIndirVeKaydet(
        yil,
        dogrulamaIlceId: ilceId,
        bugunIso: bugunIso,
        eskiYillariTemizle: eskiYillariTemizle,
      );
      _ucanPaketIndirmeleri[yil] = istek;
      try {
        indirilen = await istek;
        _paketHataBekleme.remove(yil);
        _paketHataSayilari.remove(yil);
      } catch (_) {
        _paketHataBekleme[yil] = DateTime.now();
        _paketHataSayilari[yil] = (_paketHataSayilari[yil] ?? 0) + 1;
        rethrow;
      } finally {
        if (identical(_ucanPaketIndirmeleri[yil], istek)) {
          _ucanPaketIndirmeleri.remove(yil);
        }
      }
    }

    if (indirilen.dogrulamaIlceId == ilceId &&
        indirilen.bugunIso == bugunIso) {
      return indirilen.gunler;
    }

    final cozulmus = await Isolate.run(
      () => _trVakitPaketiniCozVeFiltrele((
        bytes: indirilen.bytes,
        beklenenYil: yil,
        ilceIdStr: ilceId.toString(),
        bugunIso: bugunIso,
      )),
    );
    return cozulmus.gunler;
  }

  static Future<List<Map<String, String>>> _fetchTrVakitPaketi(
    int ilceId, {
    required int yil,
    required String bugunIso,
    required bool force,
  }) async {
    List<Map<String, String>>? aylik;

    if (!force) {
      final yerel = await _yerelPakettenOku(
        ilceId,
        yil: yil,
        bugunIso: bugunIso,
        eskiYillariTemizle: true,
      );
      if (yerel.bulundu) {
        if (yerel.gunler == null || yerel.gunler!.isEmpty) {
          throw Exception('İlçe $ilceId yerel vakit paketinde bulunamadı');
        }
        aylik = yerel.gunler;
      }
    }

    aylik ??= await _githubPakettenOku(
      ilceId,
      yil: yil,
      bugunIso: bugunIso,
      force: force,
      eskiYillariTemizle: true,
    );

    if (aylik == null || aylik.isEmpty) {
      throw Exception('İlçe $ilceId GitHub vakit paketinde bulunamadı');
    }

    var sonucListe = aylik;
    if (_kalanGunSayisi(sonucListe, bugunIso) < 7) {
      List<Map<String, String>>? sonrakiYilListe;
      final sonrakiYil = yil + 1;
      try {
        if (!force) {
          final yerelSonraki = await _yerelPakettenOku(
            ilceId,
            yil: sonrakiYil,
            bugunIso: bugunIso,
            eskiYillariTemizle: false,
          );
          if (yerelSonraki.bulundu) {
            sonrakiYilListe = yerelSonraki.gunler;
          }
        }
        sonrakiYilListe ??= await _githubPakettenOku(
          ilceId,
          yil: sonrakiYil,
          bugunIso: bugunIso,
          force: force,
          eskiYillariTemizle: false,
        );
      } catch (e) {
        debugPrint('Sonraki yıl vakit paketi atlandı: $e');
      }

      if (sonrakiYilListe != null && sonrakiYilListe.isNotEmpty) {
        sonucListe = _aylikListeleriBirlestir(sonucListe, sonrakiYilListe);
      } else {
        try {
          final emushafListe = await _fetchEmushafVerisi(
            ilceId,
            bugunIso: bugunIso,
          );
          if (emushafListe.isNotEmpty) {
            sonucListe = _aylikListeleriBirlestir(sonucListe, emushafListe);
          }
        } catch (e) {
          debugPrint('Yıl sonu emushaf birleştirme atlandı: $e');
        }
      }
    }

    return sonucListe;
  }

  static Future<({Map<String, dynamic> bugun, List<Map<String, String>> aylik})>
  _fetchDiyanetVerisi(int ilceId, {bool force = false}) async {
    final now = _sehirSimdi(turkiyeSaati: true);
    final gun = _ikiHane(now.day);
    final ay = _ikiHane(now.month);
    final bugunStr = '$gun.$ay.${now.year}';
    final bugunIsoStr = '${now.year}-$ay-$gun';

    final saglayicilar = <Future<List<Map<String, String>>> Function()>[
      () => _fetchTrVakitPaketi(
        ilceId,
        yil: now.year,
        bugunIso: bugunIsoStr,
        force: force,
      ),
      () async {
        var aylik = await _fetchImsakiyemVerisi(ilceId, bugunIso: bugunIsoStr);
        if (_kalanGunSayisi(aylik, bugunIsoStr) < 7) {
          try {
            final emushafListe = await _fetchEmushafVerisi(
              ilceId,
              bugunIso: bugunIsoStr,
            );
            if (emushafListe.isNotEmpty) {
              aylik = _aylikListeleriBirlestir(aylik, emushafListe);
            }
          } catch (e) {
            debugPrint('Yıl sonu emushaf birleştirme atlandı: $e');
          }
        }
        return aylik;
      },
      () => _fetchEmushafVerisi(ilceId, bugunIso: bugunIsoStr),
      () => _fetchMtopalVerisi(ilceId, bugunIso: bugunIsoStr),
    ];

    for (final getir in saglayicilar) {
      try {
        final aylik = await getir();
        final todayItem = _bugunuListedeBul(aylik, bugunStr, bugunIsoStr);
        if (todayItem == null) {
          throw Exception('Diyanet yanıtı bugünün tarihini içermiyor');
        }
        return (
          bugun: _aylikOgedenGunlukHarita(
            todayItem,
            timezone: 'Europe/Istanbul',
          ),
          aylik: aylik,
        );
      } catch (e) {
        debugPrint('Diyanet sağlayıcı denemesi başarısız: $e');
      }
    }

    throw Exception('Diyanet servisi geçersiz yanıt döndü');
  }

  static Future<
    ({
      List<Map<String, String>> aylik,
      String? timezone,
      double? lat,
      double? lon,
    })
  >
  _fetchAladhanMonthlyPrayerTimes(
    String city, {
    String country = '',
    bool turkiyeSaati = false,
    String? timezone,
    int? yil,
    int? ay,
  }) async {
    final now = _sehirSimdi(timezone: timezone, turkiyeSaati: turkiyeSaati);
    final hedefYil = yil ?? now.year;
    final yolEk = ay == null ? '$hedefYil' : '$hedefYil/$ay';
    final asciiCity = _toAscii(city);
    final url = country.isEmpty
        ? "https://api.aladhan.com/v1/calendarByAddress/$yolEk?address=${Uri.encodeComponent(asciiCity)}${_aladhanAyarParametreleri()}"
        : "https://api.aladhan.com/v1/calendarByCity/$yolEk?city=${Uri.encodeComponent(asciiCity)}&country=${Uri.encodeComponent(country)}${_aladhanAyarParametreleri()}";

    final response = await _aladhanIstekGonder(
      url,
      timeout: const Duration(seconds: 12),
    );
    if (response.statusCode == 200) {
      var sonuc = _aladhanTakvimYanitiniAyristir(
        utf8.decode(response.bodyBytes, allowMalformed: true),
      );
      final donenTz = sonuc.timezone;
      if (yil == null &&
          timezone == null &&
          donenTz != null &&
          donenTz.isNotEmpty) {
        final gercekYil = _sehirSimdi(
          timezone: donenTz,
          turkiyeSaati: turkiyeSaati,
        ).year;
        if (gercekYil != hedefYil) {
          try {
            final ek = await _fetchAladhanMonthlyPrayerTimes(
              city,
              country: country,
              turkiyeSaati: turkiyeSaati,
              timezone: donenTz,
              yil: gercekYil,
              ay: ay,
            );
            if (ek.aylik.isNotEmpty) {
              sonuc = (
                aylik: _aylikListeleriBirlestir(ek.aylik, sonuc.aylik),
                timezone: donenTz,
                lat: sonuc.lat ?? ek.lat,
                lon: sonuc.lon ?? ek.lon,
              );
            }
          } catch (_) {}
        }
      }
      return sonuc;
    }
    throw Exception(
      'Aladhan aylık vakitleri alınamadı (${response.statusCode})',
    );
  }

  static ({double lat, double lon}) _koordinatlariDogrulaVeNormalizeEt(
    double latitude,
    double longitude,
  ) {
    if (!latitude.isFinite || latitude < -90 || latitude > 90) {
      throw ArgumentError.value(
        latitude,
        'latitude',
        'Enlem -90 ile 90 arasında sonlu bir değer olmalıdır',
      );
    }
    if (!longitude.isFinite || longitude < -180 || longitude > 180) {
      throw ArgumentError.value(
        longitude,
        'longitude',
        'Boylam -180 ile 180 arasında sonlu bir değer olmalıdır',
      );
    }
    return (
      lat: latitude == 0 ? 0.0 : latitude,
      lon: longitude == 0 ? 0.0 : longitude,
    );
  }

  static Future<
    ({
      List<Map<String, String>> aylik,
      String? timezone,
      double? lat,
      double? lon,
    })
  >
  _fetchAladhanMonthlyByCoordinates(
    double lat,
    double lon, {
    String? timezone,
    int? yil,
    int? ay,
  }) async {
    final norm = _koordinatlariDogrulaVeNormalizeEt(lat, lon);
    final normLat = norm.lat;
    final normLon = norm.lon;
    final now = _sehirSimdi(timezone: timezone);
    final hedefYil = yil ?? now.year;
    final yolEk = ay == null ? '$hedefYil' : '$hedefYil/$ay';
    final url =
        "https://api.aladhan.com/v1/calendar/$yolEk?latitude=$normLat&longitude=$normLon${_aladhanAyarParametreleri()}";

    final response = await _aladhanIstekGonder(
      url,
      timeout: const Duration(seconds: 12),
    );
    if (response.statusCode == 200) {
      var sonuc = _aladhanTakvimYanitiniAyristir(
        utf8.decode(response.bodyBytes, allowMalformed: true),
      );
      final donenTz = sonuc.timezone;
      if (yil == null &&
          timezone == null &&
          donenTz != null &&
          donenTz.isNotEmpty) {
        final gercekYil = _sehirSimdi(timezone: donenTz).year;
        if (gercekYil != hedefYil) {
          try {
            final ek = await _fetchAladhanMonthlyByCoordinates(
              normLat,
              normLon,
              timezone: donenTz,
              yil: gercekYil,
              ay: ay,
            );
            if (ek.aylik.isNotEmpty) {
              sonuc = (
                aylik: _aylikListeleriBirlestir(ek.aylik, sonuc.aylik),
                timezone: donenTz,
                lat: sonuc.lat ?? ek.lat,
                lon: sonuc.lon ?? ek.lon,
              );
            }
          } catch (_) {}
        }
      }
      return sonuc;
    }
    throw Exception(
      'Aladhan aylık konum vakitleri alınamadı (${response.statusCode})',
    );
  }

  static ({
    List<Map<String, String>> aylik,
    String? timezone,
    double? lat,
    double? lon,
  })
  _aladhanTakvimYanitiniAyristir(String body) {
    final decoded = json.decode(body);
    final data = decoded is Map ? decoded['data'] : null;
    final List<dynamic> rawList;
    if (data is List) {
      rawList = data;
    } else if (data is Map) {
      final siraliAnahtarlar = data.keys.map((k) => k.toString()).toList()
        ..sort((a, b) {
          final na = int.tryParse(a);
          final nb = int.tryParse(b);
          if (na != null && nb != null) return na.compareTo(nb);
          if (na != null) return -1;
          if (nb != null) return 1;
          return a.compareTo(b);
        });
      rawList = <dynamic>[];
      for (final anahtar in siraliAnahtarlar) {
        final ayListesi = data[anahtar];
        if (ayListesi is List) {
          rawList.addAll(ayListesi);
        }
      }
    } else {
      throw Exception('Aladhan aylık yanıtı boş');
    }
    if (rawList.isEmpty) {
      throw Exception('Aladhan aylık yanıtı boş');
    }

    final aylik = <Map<String, String>>[];
    String? timezone;
    double? lat;
    double? lon;

    for (final raw in rawList) {
      if (raw is! Map) continue;
      final item = Map<String, dynamic>.from(raw);
      final meta = item['meta'];
      if (meta is Map) {
        if (timezone == null) {
          final tzStr = meta['timezone']?.toString().trim();
          if (tzStr != null && tzStr.isNotEmpty) {
            timezone = tzStr;
          }
        }
        if (lat == null || lon == null) {
          final adayLat = _doubleOku(meta['latitude']);
          final adayLon = _doubleOku(meta['longitude']);
          if (adayLat != null &&
              adayLon != null &&
              adayLat.isFinite &&
              adayLon.isFinite &&
              adayLat >= -90 &&
              adayLat <= 90 &&
              adayLon >= -180 &&
              adayLon <= 180) {
            lat = adayLat;
            lon = adayLon;
          }
        }
      }
      final timingsRaw = item['timings'];
      if (timingsRaw is! Map) continue;
      final timings = Map<String, dynamic>.from(timingsRaw);

      final imsak = _temizSaat(timings['Fajr']);
      final gunes = _temizSaat(timings['Sunrise']);
      final ogle = _temizSaat(timings['Dhuhr']);
      final ikindi = _temizSaat(timings['Asr']);
      final aksam = _temizSaat(timings['Maghrib']);
      final yatsi = _temizSaat(timings['Isha']);
      if (imsak.isEmpty ||
          gunes.isEmpty ||
          ogle.isEmpty ||
          ikindi.isEmpty ||
          aksam.isEmpty ||
          yatsi.isEmpty) {
        continue;
      }

      final dateRaw = item['date'];
      final greg = dateRaw is Map ? dateRaw['gregorian'] : null;
      String tarih = '';
      String iso = '';
      if (greg is Map) {
        final dateStr = greg['date']?.toString().trim() ?? '';
        final mTire = _dmyTireRegex.firstMatch(dateStr);
        if (mTire != null) {
          final d = _ikiHane(int.parse(mTire.group(1)!));
          final m = _ikiHane(int.parse(mTire.group(2)!));
          final y = mTire.group(3)!;
          tarih = '$d.$m.$y';
          iso = '$y-$m-$d';
        } else {
          final cozulmus = _tarihCiftiniCoz(dateStr, dateStr);
          tarih = cozulmus.tarih;
          iso = cozulmus.iso;
        }
        if (iso.isEmpty && greg['year'] != null && greg['day'] != null) {
          final y = greg['year'].toString();
          final dNum = int.tryParse(greg['day'].toString());
          final mNum = greg['month'] is Map
              ? int.tryParse(greg['month']['number'].toString())
              : null;
          if (dNum != null && mNum != null) {
            final d = _ikiHane(dNum);
            final m = _ikiHane(mNum);
            tarih = '$d.$m.$y';
            iso = '$y-$m-$d';
          }
        }
      }

      aylik.add({
        'tarih': tarih,
        'iso': iso,
        'hicri': _aladhanHicriTarihi(dateRaw),
        'imsak': imsak,
        'gunes': gunes,
        'ogle': ogle,
        'ikindi': ikindi,
        'aksam': aksam,
        'yatsi': yatsi,
      });
    }

    if (aylik.isEmpty) {
      throw Exception('Aladhan aylık yanıtında geçerli vakit bulunamadı');
    }

    return (aylik: aylik, timezone: timezone, lat: lat, lon: lon);
  }

  static Future<Map<String, dynamic>> fetchPrayerTimesByCoordinates(
    double latitude,
    double longitude, {
    String? cacheKey,
    int? beklenenNesil,
  }) {
    final norm = _koordinatlariDogrulaVeNormalizeEt(latitude, longitude);
    final anahtar =
        '${norm.lat.toStringAsFixed(4)},${norm.lon.toStringAsFixed(4)}|${_ayarImzasi()}|${cacheKey ?? ''}';
    final ucan = _ucanKoordinatIstekler[anahtar];
    if (ucan != null && _ucanKoordinatNesilleri[anahtar] == beklenenNesil) {
      return ucan;
    }

    final istek = _fetchPrayerTimesByCoordinatesInternal(
      norm.lat,
      norm.lon,
      cacheKey: cacheKey,
      beklenenNesil: beklenenNesil,
    );
    _ucanKoordinatIstekler[anahtar] = istek;
    _ucanKoordinatNesilleri[anahtar] = beklenenNesil;
    istek.then<void>((_) {}, onError: (_) {}).whenComplete(() {
      if (identical(_ucanKoordinatIstekler[anahtar], istek)) {
        _ucanKoordinatIstekler.remove(anahtar);
        _ucanKoordinatNesilleri.remove(anahtar);
      }
    });
    return istek;
  }

  static Future<Map<String, dynamic>> _fetchPrayerTimesByCoordinatesInternal(
    double latitude,
    double longitude, {
    String? cacheKey,
    int? beklenenNesil,
  }) async {
    String? cachedTz;
    if (cacheKey != null) {
      cachedTz = _kayitliTimezone(cacheKey);
      if (cachedTz == null) {
        try {
          final prefs = await SharedPreferences.getInstance();
          cachedTz = _kayitliTimezone(cacheKey, prefs: prefs);
        } catch (_) {}
      }
    }
    final now = _sehirSimdi(timezone: cachedTz);
    final day = now.day.toString().padLeft(2, '0');
    final month = now.month.toString().padLeft(2, '0');
    final url =
        "https://api.aladhan.com/v1/timings/$day-$month-${now.year}?latitude=$latitude&longitude=$longitude${_aladhanAyarParametreleri()}";

    final response = await _aladhanIstekGonder(
      url,
      timeout: const Duration(seconds: 5),
    );
    if (response.statusCode == 200) {
      var sonuc = _aladhanTekGunAyristir(
        utf8.decode(response.bodyBytes, allowMalformed: true),
      );
      final donenTz = sonuc['_timezone']?.toString().trim();
      if (cachedTz == null && donenTz != null && donenTz.isNotEmpty) {
        final gercekTarih = _sehirSimdi(timezone: donenTz);
        if (gercekTarih.year != now.year ||
            gercekTarih.month != now.month ||
            gercekTarih.day != now.day) {
          final gDay = gercekTarih.day.toString().padLeft(2, '0');
          final gMonth = gercekTarih.month.toString().padLeft(2, '0');
          final gUrl =
              "https://api.aladhan.com/v1/timings/$gDay-$gMonth-${gercekTarih.year}?latitude=$latitude&longitude=$longitude${_aladhanAyarParametreleri()}";
          try {
            final gYanit = await _aladhanIstekGonder(
              gUrl,
              timeout: const Duration(seconds: 5),
            );
            if (gYanit.statusCode == 200) {
              sonuc = _aladhanTekGunAyristir(
                utf8.decode(gYanit.bodyBytes, allowMalformed: true),
              );
            }
          } catch (_) {}
        }
      }
      await _resmiHicriyiKaydetVeDondur(
        sonuc,
        city: cacheKey,
        beklenenNesil: beklenenNesil,
      );
      if (cacheKey != null) {
        await _cacheLastPrayerTimes(
          cacheKey,
          sonuc,
          beklenenNesil: beklenenNesil,
        );
      }
      return sonuc;
    } else {
      throw Exception('Konuma ait vakitler alınamadı');
    }
  }

  static Future<Map<String, dynamic>> _fetchAladhanPrayerTimes(
    String city, {
    String country = '',
  }) async {
    final asciiCity = _toAscii(city);
    final url = country.isEmpty
        ? "https://api.aladhan.com/v1/timingsByAddress?address=${Uri.encodeComponent(asciiCity)}${_aladhanAyarParametreleri()}"
        : "https://api.aladhan.com/v1/timingsByCity?city=${Uri.encodeComponent(asciiCity)}&country=${Uri.encodeComponent(country)}${_aladhanAyarParametreleri()}";

    final response = await _aladhanIstekGonder(
      url,
      timeout: const Duration(seconds: 5),
    );
    if (response.statusCode == 200) {
      return _aladhanTekGunAyristir(
        utf8.decode(response.bodyBytes, allowMalformed: true),
      );
    } else {
      throw Exception('Aladhan vakitleri alınamadı (${response.statusCode})');
    }
  }

  static double? _doubleOku(dynamic deger) {
    if (deger is num) return deger.toDouble();
    if (deger is String) return double.tryParse(deger.trim());
    return null;
  }

  static Map<String, dynamic> _aladhanTekGunAyristir(String body) {
    final decoded = json.decode(body);
    if (decoded is! Map) {
      throw Exception('Aladhan yanıtı geçersiz');
    }
    final data = decoded['data'];
    if (data is! Map) {
      throw Exception('Aladhan veri alanı geçersiz');
    }
    final timingsRaw = data['timings'];
    if (timingsRaw is! Map) {
      throw Exception('Aladhan vakit alanı eksik');
    }
    final timings = Map<String, dynamic>.from(timingsRaw);
    final meta = data['meta'];
    final timezone = meta is Map ? meta['timezone']?.toString() : null;
    double? lat;
    double? lon;
    if (meta is Map) {
      final adayLat = _doubleOku(meta['latitude']);
      final adayLon = _doubleOku(meta['longitude']);
      if (adayLat != null &&
          adayLon != null &&
          adayLat.isFinite &&
          adayLon.isFinite &&
          adayLat >= -90 &&
          adayLat <= 90 &&
          adayLon >= -180 &&
          adayLon <= 180) {
        lat = adayLat;
        lon = adayLon;
      }
    }
    final sonuc = _aladhanVakitHaritasi(timings, timezone, lat: lat, lon: lon);
    final dateRaw = data['date'];
    final tarihler = _aladhanGregoryenTarihi(dateRaw);
    if (tarihler.tarih.isNotEmpty) sonuc['tarih'] = tarihler.tarih;
    if (tarihler.iso.isNotEmpty) sonuc['iso'] = tarihler.iso;
    final hicri = _aladhanHicriTarihi(dateRaw);
    if (hicri.isNotEmpty) sonuc['hicri'] = hicri;
    const gerekli = ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
    if (gerekli.any((k) => (sonuc[k]?.toString() ?? '').isEmpty)) {
      throw Exception('Aladhan vakit saatleri eksik');
    }
    return sonuc;
  }

  static String _aladhanHicriTarihi(dynamic dateRaw) {
    if (dateRaw is! Map) return '';
    final hijri = dateRaw['hijri'];
    if (hijri is! Map) return '';
    final gun = _sayiCoz(hijri['day']);
    final ayRaw = hijri['month'];
    final ay = ayRaw is Map ? _sayiCoz(ayRaw['number']) : _sayiCoz(ayRaw);
    final yil = _sayiCoz(hijri['year']);
    final metin = _hicriMetni(gun, ay, yil);
    if (metin.isNotEmpty) return metin;
    final tarih = hijri['date']?.toString().trim() ?? '';
    final eslesme =
        RegExp(r'^(\d{1,2})-(\d{1,2})-(\d{4})$').firstMatch(tarih);
    if (eslesme != null) {
      return _hicriMetni(
        int.tryParse(eslesme.group(1)!),
        int.tryParse(eslesme.group(2)!),
        int.tryParse(eslesme.group(3)!),
      );
    }
    return '';
  }

  static ({String tarih, String iso}) _aladhanGregoryenTarihi(
    dynamic dateRaw,
  ) {
    if (dateRaw is! Map) return (tarih: '', iso: '');
    final greg = dateRaw['gregorian'];
    if (greg is! Map) return (tarih: '', iso: '');
    final dateStr = greg['date']?.toString().trim() ?? '';
    final mTire = _dmyTireRegex.firstMatch(dateStr);
    if (mTire != null) {
      final d = _ikiHane(int.parse(mTire.group(1)!));
      final m = _ikiHane(int.parse(mTire.group(2)!));
      final y = mTire.group(3)!;
      return (tarih: '$d.$m.$y', iso: '$y-$m-$d');
    }
    final y = greg['year']?.toString();
    final dNum = int.tryParse(greg['day']?.toString() ?? '');
    final mNum = greg['month'] is Map
        ? int.tryParse(greg['month']['number'].toString())
        : int.tryParse(greg['month']?.toString() ?? '');
    if (y != null && dNum != null && mNum != null) {
      final d = _ikiHane(dNum);
      final m = _ikiHane(mNum);
      return (tarih: '$d.$m.$y', iso: '$y-$m-$d');
    }
    final cozulmus = _tarihCiftiniCoz(dateStr, dateStr);
    return (tarih: cozulmus.tarih, iso: cozulmus.iso);
  }

  static Map<String, dynamic> _aladhanVakitHaritasi(
    Map<String, dynamic> timings,
    String? timezone, {
    double? lat,
    double? lon,
  }) {
    final fajr = _temizSaat(timings['Fajr']);
    final sunrise = _temizSaat(timings['Sunrise']);
    final dhuhr = _temizSaat(timings['Dhuhr']);
    final asr = _temizSaat(timings['Asr']);
    final maghrib = _temizSaat(timings['Maghrib']);
    final isha = _temizSaat(timings['Isha']);
    return {
      'Fajr': fajr,
      'Sunrise': sunrise,
      'Dhuhr': dhuhr,
      'Asr': asr,
      'Maghrib': maghrib,
      'Isha': isha,
      'imsak': fajr,
      'gunes': sunrise,
      'ogle': dhuhr,
      'ikindi': asr,
      'aksam': maghrib,
      'yatsi': isha,
      if (timezone != null && timezone.isNotEmpty) '_timezone': timezone,
      if (lat != null && lon != null) '_lat': lat,
      if (lat != null && lon != null) '_lon': lon,
    };
  }

  static String _aladhanAyarParametreleri() {
    final yontem = StorageService.hesaplamaYontemi();
    final mezhep = StorageService.mezhep();
    final enlem = StorageService.yuksekEnlem();
    final buffer = StringBuffer('&method=$yontem&school=$mezhep');
    if (enlem > 0) buffer.write('&latitudeAdjustmentMethod=$enlem');
    return buffer.toString();
  }

  static String _ayarImzasi() =>
      '${StorageService.hesaplamaYontemi()}-'
      '${StorageService.mezhep()}-'
      '${StorageService.yuksekEnlem()}';

  static String _toAscii(String text) {
    final ascii = text
        .replaceAll('İ', 'I')
        .replaceAll('ı', 'i')
        .replaceAll('Ş', 'S')
        .replaceAll('ş', 's')
        .replaceAll('Ğ', 'G')
        .replaceAll('ğ', 'g')
        .replaceAll('Ü', 'U')
        .replaceAll('ü', 'u')
        .replaceAll('Ö', 'O')
        .replaceAll('ö', 'o')
        .replaceAll('Ç', 'C')
        .replaceAll('ç', 'c');
    final upper = ascii.trim().toUpperCase();
    if (upper == 'SINGAPUR') return 'Singapore';
    if (upper == 'ISLAMABAD') return 'Islamabad';
    return ascii;
  }

  static DateTime turkiyeSimdi([DateTime? utcZaman]) {
    final utc = (utcZaman ?? DateTime.now()).toUtc();
    return utc.add(const Duration(hours: 3));
  }

  static bool _turkiyeSehriMi(String city) {
    if (city.contains(',')) return false;
    final normalized = _normalize(_cleanCityName(city));
    return diyanetIlceKodlari[normalized] != null ||
        _normalizeTurkiyeSehirleri.contains(normalized);
  }

  static DateTime _sehirSimdi({String? timezone, bool turkiyeSaati = false}) {
    final sunni = debugSunniSimdi;
    if (sunni != null) {
      return DateTime(
        sunni.year,
        sunni.month,
        sunni.day,
        sunni.hour,
        sunni.minute,
        sunni.second,
      );
    }
    if (turkiyeSaati) return turkiyeSimdi();
    final zone = timezone?.trim();
    if (zone != null &&
        zone.isNotEmpty &&
        tz.timeZoneDatabase.locations.containsKey(zone)) {
      final t = tz.TZDateTime.now(tz.getLocation(zone));
      return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second);
    }
    return DateTime.now();
  }

  static Map<String, dynamic>? _readAtomikHarita(
    SharedPreferences prefs,
    String anahtar,
    String city,
  ) {
    try {
      final raw = prefs.getString(anahtar);
      if (raw == null || raw.isEmpty) return null;
      final decoded = json.decode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['sehir']?.toString() != _normalize(city)) return null;
      if (decoded['ayar']?.toString() != _ayarImzasi()) return null;
      return decoded;
    } catch (_) {
      return null;
    }
  }

  static Map<String, dynamic>? _readDiskMonthlyAtomik(
    SharedPreferences prefs,
    String city,
  ) => _readAtomikHarita(prefs, _kAtomikAylik, city);

  static Map<String, dynamic>? _readDiskSingleAtomik(
    SharedPreferences prefs,
    String city,
  ) => _readAtomikHarita(prefs, _kAtomikTekGun, city);

  static String? _kayitliTimezone(String city, {SharedPreferences? prefs}) {
    final memTz = _aylikOnbellek[_aylikOnbellekAnahtari(city)]?.timezone
        ?.trim();
    if (memTz != null && memTz.isNotEmpty) return memTz;
    if (prefs != null) {
      final atomikAylik = _readDiskMonthlyAtomik(prefs, city);
      final atomikAylikTz = atomikAylik?['timezone']?.toString().trim();
      if (atomikAylikTz != null && atomikAylikTz.isNotEmpty) {
        return atomikAylikTz;
      }
      final atomikTek = _readDiskSingleAtomik(prefs, city);
      final atomikTekTz = atomikTek?['timezone']?.toString().trim();
      if (atomikTekTz != null && atomikTekTz.isNotEmpty) {
        return atomikTekTz;
      }
      final normSehir = _normalize(city);
      if (prefs.getString('cache_aylik_vakitler_sehir') == normSehir) {
        final diskTz = prefs.getString('cache_aylik_vakitler_timezone')?.trim();
        if (diskTz != null && diskTz.isNotEmpty) return diskTz;
      }
      if (prefs.getString('cache_vakitler_sehir') == normSehir) {
        try {
          final jsonStr = prefs.getString('cache_vakitler_json');
          if (jsonStr != null && jsonStr.isNotEmpty) {
            final decoded = json.decode(jsonStr);
            if (decoded is Map) {
              final gunTz = decoded['_timezone']?.toString().trim();
              if (gunTz != null && gunTz.isNotEmpty) return gunTz;
            }
          }
        } catch (_) {}
      }
    }
    return _turkiyeSehriMi(city) ? 'Europe/Istanbul' : null;
  }

  static String _bugunKisa({bool turkiyeSaati = false, String? timezone}) {
    final now = _sehirSimdi(timezone: timezone, turkiyeSaati: turkiyeSaati);
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  static Future<void> _cacheLastPrayerTimes(
    String city,
    Map<String, dynamic> vakitler, {
    int? beklenenNesil,
  }) async {
    return _diskCacheSiradaYaz(() async {
      if (beklenenNesil != null && beklenenNesil != _aktifSehirNesli) {
        return;
      }
      try {
        final prefs = await SharedPreferences.getInstance();
        if (beklenenNesil != null && beklenenNesil != _aktifSehirNesli) {
          return;
        }
        final tzName = vakitler['_timezone']?.toString().trim();
        final efektifTz = (tzName != null && tzName.isNotEmpty)
            ? tzName
            : _kayitliTimezone(city, prefs: prefs);
        final tarih = _bugunKisa(
          turkiyeSaati: _turkiyeSehriMi(city),
          timezone: efektifTz,
        );
        final atomik = <String, dynamic>{
          'sehir': _normalize(city),
          'ayar': _ayarImzasi(),
          'tarih': tarih,
          if (efektifTz != null && efektifTz.isNotEmpty) 'timezone': efektifTz,
          'veri': vakitler,
        };
        await prefs.setString(_kAtomikTekGun, json.encode(atomik));
      } catch (_) {}
    });
  }

  static ({double lat, double lon})? _atomikKoordinatOku(
    Map<String, dynamic>? atomik,
  ) {
    if (atomik == null) return null;
    final adayLat = _doubleOku(atomik['lat']);
    final adayLon = _doubleOku(atomik['lon']);
    if (adayLat != null &&
        adayLon != null &&
        adayLat.isFinite &&
        adayLon.isFinite &&
        adayLat >= -90 &&
        adayLat <= 90 &&
        adayLon >= -180 &&
        adayLon <= 180) {
      return (lat: adayLat, lon: adayLon);
    }
    return null;
  }

  static List<Map<String, String>> _gecmisGunleriAyikla(
    List<Map<String, String>> kaynak,
    String city, {
    String? timezone,
    SharedPreferences? prefs,
  }) {
    if (kaynak.isEmpty) return const [];
    final tzName = timezone ?? _kayitliTimezone(city, prefs: prefs);
    final bugunIso = _bugunKisa(
      turkiyeSaati: _turkiyeSehriMi(city),
      timezone: tzName,
    );
    final guncel = <Map<String, String>>[
      for (final gun in kaynak)
        if ((_gunIsoCoz(gun) ?? (gun['iso'] ?? '').trim()).isEmpty ||
            (_gunIsoCoz(gun) ?? (gun['iso'] ?? '').trim())
                    .compareTo(bugunIso) >=
                0)
          Map<String, String>.from(gun),
    ];
    return guncel.isNotEmpty ? guncel : _listeKopyala(kaynak);
  }

  static Future<void> _cacheMonthlyPrayerTimes(
    String city,
    List<Map<String, String>> liste, {
    String? timezone,
    double? lat,
    double? lon,
    int? beklenenNesil,
  }) async {
    if (beklenenNesil != null &&
        (beklenenNesil < 0 ||
            beklenenNesil != _aktifSehirNesli ||
            _aktifSehirAnahtari != _normalize(city))) {
      return;
    }
    final anahtar = _aylikOnbellekAnahtari(city);
    final simdi = DateTime.now();
    _aylikOnbellek[anahtar] = (
      aylik: _listeKopyala(liste),
      timezone: timezone,
      lat: lat,
      lon: lon,
    );
    _aylikOnbellekZamani[anahtar] = simdi;
    return _diskCacheSiradaYaz(() async {
      if (beklenenNesil != null &&
          (beklenenNesil < 0 ||
              beklenenNesil != _aktifSehirNesli ||
              _aktifSehirAnahtari != _normalize(city))) {
        return;
      }
      try {
        final prefs = await SharedPreferences.getInstance();
        if (beklenenNesil != null && beklenenNesil != _aktifSehirNesli) {
          return;
        }
        final tzName = (timezone != null && timezone.isNotEmpty)
            ? timezone
            : _kayitliTimezone(city, prefs: prefs);
        final ay = _bugunKisa(
          turkiyeSaati: _turkiyeSehriMi(city),
          timezone: tzName,
        ).substring(0, 7);
        final atomik = <String, dynamic>{
          'sehir': _normalize(city),
          'ayar': _ayarImzasi(),
          'zaman': simdi.millisecondsSinceEpoch,
          'ay': ay,
          if (timezone != null && timezone.isNotEmpty) 'timezone': timezone,
          if (lat != null && lon != null) 'lat': lat,
          if (lat != null && lon != null) 'lon': lon,
          'veri': liste,
        };
        await prefs.setString(_kAtomikAylik, json.encode(atomik));
      } catch (_) {}
    });
  }

  static List<Map<String, String>>? _readDiskMonthlyCache(
    SharedPreferences prefs,
    String city, {
    Map<String, dynamic>? atomik,
  }) {
    try {
      final atomikKayit = atomik ?? _readDiskMonthlyAtomik(prefs, city);
      final dynamic decoded;
      if (atomikKayit != null) {
        decoded = atomikKayit['veri'];
      } else {
        if (prefs.getString('cache_aylik_vakitler_sehir') != _normalize(city)) {
          return null;
        }
        if (prefs.getString('cache_aylik_vakitler_ayar') != _ayarImzasi()) {
          return null;
        }
        final raw = prefs.getString('cache_aylik_vakitler_json');
        if (raw == null || raw.isEmpty) return null;
        decoded = json.decode(raw);
      }
      if (decoded is! List) return null;
      final sonuc = <Map<String, String>>[];
      for (final item in decoded) {
        if (item is Map) {
          sonuc.add(
            item.map((k, v) => MapEntry(k.toString(), v?.toString() ?? '')),
          );
        }
      }
      return sonuc.isEmpty ? null : sonuc;
    } catch (_) {
      return null;
    }
  }

  static ({Map<String, dynamic> gun, bool yenileGerekli})?
  _aylikOnbellektenBugunuBul(
    SharedPreferences prefs,
    String city, {
    required String bugunIso,
  }) {
    final atomik = _readDiskMonthlyAtomik(prefs, city);
    final diskListe = _readDiskMonthlyCache(prefs, city, atomik: atomik);
    final memKey = _aylikOnbellekAnahtari(city);
    final memKayit = diskListe == null ? _aylikOnbellek[memKey] : null;
    final liste = diskListe ?? memKayit?.aylik;
    if (liste == null || liste.isEmpty) return null;

    final bugunTarih = _isoToTarih(bugunIso);
    for (final gun in liste) {
      if (gun['iso'] == bugunIso || gun['tarih'] == bugunTarih) {
        final tz = _turkiyeSehriMi(city)
            ? 'Europe/Istanbul'
            : (diskListe != null
                  ? (atomik != null
                        ? atomik['timezone']?.toString()
                        : prefs.getString('cache_aylik_vakitler_timezone'))
                  : memKayit?.timezone);

        final kalanGun = _kalanGunSayisi(liste, bugunIso);
        final zaman = diskListe != null
            ? _disktenAylikZamani(prefs, atomik: atomik)
            : _aylikOnbellekZamani[memKey];
        final kayitliAy = diskListe != null
            ? (atomik != null
                  ? atomik['ay']?.toString()
                  : prefs.getString('cache_aylik_vakitler_ay'))
            : null;
        final buAy = bugunIso.substring(0, 7);
        final yas = zaman == null ? null : DateTime.now().difference(zaman);
        final yillikOnbellek = liste.length >= 40;
        final yenileGerekli = yillikOnbellek
            ? (kalanGun < 7 || (yas != null && yas > const Duration(days: 90)))
            : (kalanGun < 5 ||
                  (yas != null && yas > const Duration(days: 7)) ||
                  (kayitliAy != null &&
                      kayitliAy.isNotEmpty &&
                      kayitliAy != buAy));

        final koord = diskListe != null
            ? _atomikKoordinatOku(atomik)
            : (memKayit?.lat != null && memKayit?.lon != null
                  ? (lat: memKayit!.lat!, lon: memKayit.lon!)
                  : null);
        return (
          gun: _aylikOgedenGunlukHarita(
            gun,
            timezone: tz,
            lat: koord?.lat,
            lon: koord?.lon,
          ),
          yenileGerekli: yenileGerekli,
        );
      }
    }
    return null;
  }

  static Future<Map<String, dynamic>?> cachedPrayerTimes(
    String city, {
    bool anyDate = false,
  }) => _getCachedPrayerTimes(city, anyDate: anyDate);

  static String? _gunIsoCoz(Map<String, String> gun) {
    final iso = (gun['iso'] ?? '').trim();
    if (iso.length == 10 && iso[4] == '-' && iso[7] == '-') {
      return iso;
    }
    final tarih = (gun['tarih'] ?? '').trim();
    final parca = tarih.split('.');
    if (parca.length == 3 &&
        parca[0].length == 2 &&
        parca[1].length == 2 &&
        parca[2].length == 4) {
      return '${parca[2]}-${parca[1]}-${parca[0]}';
    }
    return null;
  }

  static Future<List<Map<String, dynamic>>> cachedUpcomingPrayerDays(
    String city, {
    int gunSayisi = 7,
    String? baslangicIso,
  }) async {
    if (city.trim().isEmpty ||
        city == StorageService.varsayilanSehir ||
        gunSayisi <= 0) {
      return const [];
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final atomik = _readDiskMonthlyAtomik(prefs, city);
      final diskListe = _readDiskMonthlyCache(prefs, city, atomik: atomik);
      final memKey = _aylikOnbellekAnahtari(city);
      final memKayit = diskListe == null ? _aylikOnbellek[memKey] : null;
      final liste = diskListe ?? memKayit?.aylik;
      if (liste == null || liste.isEmpty) return const [];

      final tzName = _turkiyeSehriMi(city)
          ? 'Europe/Istanbul'
          : (diskListe != null
                ? (atomik != null
                      ? atomik['timezone']?.toString()
                      : prefs.getString('cache_aylik_vakitler_timezone'))
                : memKayit?.timezone);
      final baslangic = (baslangicIso != null && baslangicIso.length == 10)
          ? baslangicIso
          : _bugunKisa(
              turkiyeSaati: _turkiyeSehriMi(city),
              timezone: tzName,
            );

      final sirali = <String, Map<String, String>>{};
      for (final gun in liste) {
        final iso = _gunIsoCoz(gun);
        if (iso == null || iso.compareTo(baslangic) < 0) continue;
        sirali.putIfAbsent(iso, () => gun);
      }
      if (sirali.isEmpty) return const [];

      final isolar = sirali.keys.toList()..sort();
      final sonuc = <Map<String, dynamic>>[];
      for (final iso in isolar.take(gunSayisi)) {
        final oge = sirali[iso]!;
        final harita = _aylikOgedenGunlukHarita(oge, timezone: tzName);
        if ((harita['iso']?.toString().trim() ?? '').isEmpty) {
          harita['iso'] = iso;
        }
        sonuc.add(harita);
      }
      return sonuc;
    } catch (_) {
      return const [];
    }
  }

  static Future<Map<String, dynamic>?> _getCachedPrayerTimes(
    String city, {
    bool anyDate = false,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final normSehir = _normalize(city);
      final ayar = _ayarImzasi();

      final atomikTek = _readDiskSingleAtomik(prefs, city);
      Map<String, dynamic>? tekGunMap;
      String? kayitliTarih;
      if (atomikTek != null && atomikTek['veri'] is Map<String, dynamic>) {
        tekGunMap = atomikTek['veri'] as Map<String, dynamic>;
        kayitliTarih = atomikTek['tarih']?.toString();
      } else {
        final kayitliSehir = prefs.getString('cache_vakitler_sehir');
        kayitliTarih = prefs.getString('cache_vakitler_tarih');
        final tekGunEslesiyor =
            kayitliSehir == normSehir &&
            prefs.getString('cache_vakitler_ayar') == ayar;
        if (tekGunEslesiyor) {
          final jsonStr = prefs.getString('cache_vakitler_json');
          if (jsonStr != null) {
            try {
              final decoded = json.decode(jsonStr);
              if (decoded is Map<String, dynamic>) {
                tekGunMap = decoded;
              }
            } catch (_) {
              tekGunMap = null;
            }
          }
        }
      }

      final tekGunTz = tekGunMap?['_timezone']?.toString().trim();
      final tzName = (tekGunTz != null && tekGunTz.isNotEmpty)
          ? tekGunTz
          : _kayitliTimezone(city, prefs: prefs);
      final bugunIso = _bugunKisa(
        turkiyeSaati: _turkiyeSehriMi(city),
        timezone: tzName,
      );

      if (tekGunMap != null && kayitliTarih == bugunIso) {
        return tekGunMap;
      }

      final aylikBugun = _aylikOnbellektenBugunuBul(
        prefs,
        city,
        bugunIso: bugunIso,
      );
      if (aylikBugun != null) {
        final gun = aylikBugun.gun;
        if ((gun['_lat'] == null || gun['_lon'] == null) && tekGunMap != null) {
          final tekLat = _doubleOku(tekGunMap['_lat']);
          final tekLon = _doubleOku(tekGunMap['_lon']);
          if (tekLat != null &&
              tekLon != null &&
              tekLat.isFinite &&
              tekLon.isFinite &&
              tekLat >= -90 &&
              tekLat <= 90 &&
              tekLon >= -180 &&
              tekLon <= 180) {
            gun['_lat'] = tekLat;
            gun['_lon'] = tekLon;
          }
        }
        return gun;
      }

      if (anyDate && tekGunMap != null) {
        return tekGunMap;
      }
    } catch (_) {}
    return null;
  }
}
