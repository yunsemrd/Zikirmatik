import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'cities.dart';

class PrayerService {
  /// 81 Türkiye ilinin resmi Diyanet İlçe ID eşleştirmesi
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

  /// Bilinen dünya şehirleri için ülke haritası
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

  /// Türkçe karakterleri ASCII eşdeğerine dönüştürür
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

  /// Şehir adını temizler (Örn: "LONDRA (LONDON)" -> "London")
  static String _cleanCityName(String city) {
    if (city.contains('(') && city.contains(')')) {
      final startIndex = city.indexOf('(') + 1;
      final endIndex = city.indexOf(')');
      return city.substring(startIndex, endIndex).trim();
    }
    return city.trim();
  }

  /// Şehir adına veya koordinata göre ezan vakitlerini çeker
  /// Hibrit Mimari: Öncelik %100 Diyanet verisi, yedek olarak Aladhan (Method 13)
  static Future<Map<String, dynamic>> fetchPrayerTimes(String city) async {
    // 1. Koordinat formatında mı? ("41.01, 28.97")
    if (city.contains(',')) {
      final parts = city.split(',');
      final lat = double.tryParse(parts[0].trim());
      final lon = double.tryParse(parts[1].trim());
      if (lat != null && lon != null) {
        return await fetchPrayerTimesByCoordinates(lat, lon);
      }
    }

    final cleanCity = _cleanCityName(city);
    final normalized = _normalize(cleanCity);

    // 2. Türkiye şehri mi?
    final int? diyanetIlceId = diyanetIlceKodlari[normalized];
    final bool isTurkishCity = diyanetIlceId != null ||
        turkiyeSehirleri.any(
          (s) => _normalize(s) == normalized,
        );

    if (isTurkishCity && diyanetIlceId != null) {
      // 1. ÖNCELİK: Doğrudan Resmi Diyanet API'si (0 dakika fark)
      try {
        final vakitler = await _fetchDiyanetPrayerTimes(diyanetIlceId);
        await _cacheLastPrayerTimes(city, vakitler);
        return vakitler;
      } catch (e) {
        debugPrint("Diyanet API hatası, Aladhan fallback'e geçiliyor: $e");
      }

      // 2. YEDEK (Fallback): Aladhan API (method=13, Diyanet)
      try {
        final vakitler = await _fetchAladhanPrayerTimes(cleanCity, country: 'Turkey');
        await _cacheLastPrayerTimes(city, vakitler);
        return vakitler;
      } catch (e) {
        debugPrint("Aladhan API hatası: $e");
      }
    } else {
      // Uluslararası veya Özel Şehirler için Aladhan
      final detectedCountry = dunyaUlkeleri[normalized] ?? '';
      try {
        final vakitler = await _fetchAladhanPrayerTimes(cleanCity, country: detectedCountry);
        await _cacheLastPrayerTimes(city, vakitler);
        return vakitler;
      } catch (e) {
        debugPrint("Uluslararası Aladhan hatası: $e");
      }
    }

    // 3. ÇEVRİMDIŞI ÖNBELLEK: İnternet tamamen kesilmişse son kaydedilen vakti dön
    final cached = await _getCachedPrayerTimes(city);
    if (cached != null) {
      debugPrint("İnternet yok, önbellekten gösteriliyor: $city");
      return cached;
    }

    throw Exception('Vakitler alınamadı. Lütfen internet bağlantınızı kontrol edin.');
  }

  /// Doğrudan Diyanet resmi verisi çeker (namazvakti.mtopal.dev altyapısı)
  static Future<Map<String, dynamic>> _fetchDiyanetPrayerTimes(int ilceId) async {
    final url = "https://namazvakti.mtopal.dev/vakitler/$ilceId";
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Zikirmatik/1.0',
        'Accept': 'application/json',
      },
    ).timeout(const Duration(seconds: 4));

    if (response.statusCode == 200) {
      final list = json.decode(response.body);
      if (list is List && list.isNotEmpty) {
        // Bugünün vakitlerini bul (veya ilk elemanı al)
        final now = DateTime.now();
        final bugunStr =
            '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';

        Map<String, dynamic> todayItem = list.first;
        for (var item in list) {
          if (item['MiladiTarihKisa'] == bugunStr ||
              item['MiladiTarihKisaIso8601'] == bugunStr) {
            todayItem = item;
            break;
          }
        }

        return {
          'Fajr': todayItem['Imsak'],
          'Sunrise': todayItem['Gunes'],
          'Dhuhr': todayItem['Ogle'],
          'Asr': todayItem['Ikindi'],
          'Maghrib': todayItem['Aksam'],
          'Isha': todayItem['Yatsi'],
          'imsak': todayItem['Imsak'],
          'gunes': todayItem['Gunes'],
          'ogle': todayItem['Ogle'],
          'ikindi': todayItem['Ikindi'],
          'aksam': todayItem['Aksam'],
          'yatsi': todayItem['Yatsi'],
        };
      }
    }
    throw Exception('Diyanet servisi geçersiz yanıt döndü');
  }

  /// Koordinata göre namaz vakitlerini çeker (GPS konumu ile)
  static Future<Map<String, dynamic>> fetchPrayerTimesByCoordinates(
      double latitude, double longitude) async {
    final now = DateTime.now();
    final day = now.day.toString().padLeft(2, '0');
    final month = now.month.toString().padLeft(2, '0');
    final url =
        "https://api.aladhan.com/v1/timings/$day-$month-${now.year}?latitude=$latitude&longitude=$longitude&method=13";

    final response =
        await http.get(Uri.parse(url)).timeout(const Duration(seconds: 5));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final timings = Map<String, dynamic>.from(data['data']['timings']);
      return {
        'Fajr': timings['Fajr'],
        'Sunrise': timings['Sunrise'],
        'Dhuhr': timings['Dhuhr'],
        'Asr': timings['Asr'],
        'Maghrib': timings['Maghrib'],
        'Isha': timings['Isha'],
        'imsak': timings['Fajr'],
        'gunes': timings['Sunrise'],
        'ogle': timings['Dhuhr'],
        'ikindi': timings['Asr'],
        'aksam': timings['Maghrib'],
        'yatsi': timings['Isha'],
      };
    } else {
      throw Exception('Konuma ait vakitler alınamadı');
    }
  }

  /// Aladhan API ile şehir bazlı çekme (Diyanet Method: 13)
  static Future<Map<String, dynamic>> _fetchAladhanPrayerTimes(
    String city, {
    String country = '',
  }) async {
    // Şehir ismini ASCII karakterlere dönüştürerek Aladhan 503 geocoding hatasını engelle
    final asciiCity = _toAscii(city);
    final countryParam = country.isNotEmpty ? "&country=${Uri.encodeComponent(country)}" : "";
    final url =
        "https://api.aladhan.com/v1/timingsByCity?city=${Uri.encodeComponent(asciiCity)}$countryParam&method=13";

    final response =
        await http.get(Uri.parse(url)).timeout(const Duration(seconds: 5));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final timings = Map<String, dynamic>.from(data['data']['timings']);
      return {
        'Fajr': timings['Fajr'],
        'Sunrise': timings['Sunrise'],
        'Dhuhr': timings['Dhuhr'],
        'Asr': timings['Asr'],
        'Maghrib': timings['Maghrib'],
        'Isha': timings['Isha'],
        'imsak': timings['Fajr'],
        'gunes': timings['Sunrise'],
        'ogle': timings['Dhuhr'],
        'ikindi': timings['Asr'],
        'aksam': timings['Maghrib'],
        'yatsi': timings['Isha'],
      };
    } else {
      throw Exception('Aladhan vakitleri alınamadı (${response.statusCode})');
    }
  }

  /// Aladhan sorgusu için şehir adını ASCII karakterlere çevirir
  static String _toAscii(String text) {
    return text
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
  }

  /// Başarılı çekilen vakitleri cihaz hafızasına önbellekler
  static Future<void> _cacheLastPrayerTimes(
      String city, Map<String, dynamic> vakitler) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cache_vakitler_json', json.encode(vakitler));
      await prefs.setString('cache_vakitler_sehir', city);
    } catch (_) {}
  }

  /// Cihaz hafızasındaki son vakitleri okur (çevrimdışı modu)
  static Future<Map<String, dynamic>?> _getCachedPrayerTimes(String city) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString('cache_vakitler_json');
      if (jsonStr != null) {
        final decoded = json.decode(jsonStr);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      }
    } catch (_) {}
    return null;
  }
}
