import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static SharedPreferences? _prefs;

  static Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  static Future<Map<String, dynamic>> loadAll() async {
    final prefs = await _getPrefs();
    return {
      'counter': prefs.getInt('Zikir Sayisi') ?? 0,
      'zikir': prefs.getString('zikir tipi') ?? "subhanallah",
      'city': prefs.getString('secili sehir') ?? "DÜZCE",
      'language': prefs.getString('uygulama_dili'),
    };
  }

  static Future<void> saveCounter(int counter) async {
    final prefs = await _getPrefs();
    await prefs.setInt('Zikir Sayisi', counter);
  }

  static Future<void> saveZikir(String zikir) async {
    final prefs = await _getPrefs();
    await prefs.setString('zikir tipi', zikir);
  }

  static Future<void> saveCity(String city) async {
    final prefs = await _getPrefs();
    await prefs.setString('secili sehir', city);
  }

  static Future<void> saveLanguage(String languageCode) async {
    final prefs = await _getPrefs();
    await prefs.setString('uygulama_dili', languageCode);
  }
}
