part of '../storage_service.dart';

const String _kToplamZikir = 'toplam_zikir';
const String _kZikirSayaclari = 'zikir_sayaclari';
const String _kTesbihatDurum = 'tesbihat_durum';

Map<String, int> _zikirSayaclariSync() {
  final prefs = StorageService._prefs;
  if (prefs == null) return <String, int>{};
  final ham = prefs.getString(_kZikirSayaclari);
  final sonuc = <String, int>{};
  if (ham != null && ham.isNotEmpty) {
    try {
      final decoded = jsonDecode(ham);
      if (decoded is Map) {
        for (final entry in decoded.entries) {
          final ad = entry.key.toString();
          final deger = entry.value;
          if (ad.isNotEmpty && deger is num && deger >= 0) {
            sonuc[ad] = deger.toInt();
          }
        }
      }
    } catch (_) {}
  }
  if (sonuc.isEmpty) {
    final eskiSayac = prefs.getInt('Zikir Sayisi') ?? 0;
    if (eskiSayac > 0) {
      final aktifZikir = prefs.getString('zikir tipi') ?? 'subhanallah';
      sonuc[aktifZikir] = eskiSayac;
    }
  }
  return sonuc;
}

int _zikirSayaciFor(String zikir) {
  final harita = _zikirSayaclariSync();
  if (harita.containsKey(zikir)) return harita[zikir]!;
  final aktifZikir =
      StorageService._prefs?.getString('zikir tipi') ?? 'subhanallah';
  if (zikir == aktifZikir) return StorageService._prefs?.getInt('Zikir Sayisi') ?? 0;
  return 0;
}

Future<void> _saveZikirSayaci(String zikir, int counter) {
  return StorageService._zikirSiradaYaz(() async {
    final temiz = counter < 0 ? 0 : counter;
    final prefs = StorageService._prefs ?? await StorageService._getPrefs();
    final aktifZikir = prefs.getString('zikir tipi') ?? 'subhanallah';
    final harita = _zikirSayaclariSync();
    harita[zikir] = temiz;
    await Future.wait([
      if (zikir == aktifZikir) prefs.setInt('Zikir Sayisi', temiz),
      prefs.setString(_kZikirSayaclari, jsonEncode(harita)),
    ]);
  });
}

Future<void> _saveZikirDurumu({
  required String aktifZikir,
  required Map<String, int> sayaclar,
  int? toplamZikir,
}) {
  return StorageService._zikirSiradaYaz(() async {
    final prefs = StorageService._prefs ?? await StorageService._getPrefs();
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

Future<void> _saveCounter(int counter) {
  return StorageService._zikirSiradaYaz(() async {
    final temiz = counter < 0 ? 0 : counter;
    final prefs = StorageService._prefs ?? await StorageService._getPrefs();
    final aktifZikir = prefs.getString('zikir tipi') ?? 'subhanallah';
    final harita = _zikirSayaclariSync();
    harita[aktifZikir] = temiz;
    await Future.wait([
      prefs.setInt('Zikir Sayisi', temiz),
      prefs.setString(_kZikirSayaclari, jsonEncode(harita)),
    ]);
  });
}

({int adimIndex, List<int> sayaclar, int zamanMs})? _tesbihatDurumuSync({
  DateTime? simdi,
  int adimSayisi = 7,
}) {
  final ham = StorageService._prefs?.getString(_kTesbihatDurum);
  if (ham == null || ham.isEmpty) return null;
  try {
    final decoded = jsonDecode(ham);
    if (decoded is! Map) return null;
    final adim = StorageService._jsonTamsayi(decoded['adim']);
    final sayaclarHam = decoded['sayaclar'];
    final zamanMs = StorageService._jsonTamsayi(decoded['zaman']);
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
      final sayi = StorageService._jsonTamsayi(oge);
      if (sayi == null || sayi < 0) return null;
      sayaclar.add(sayi);
    }
    if (adim == 0 && sayaclar.every((s) => s == 0)) return null;
    final fark = (simdi ?? DateTime.now()).millisecondsSinceEpoch - zamanMs;
    if (fark < 0 || fark > StorageService.tesbihatDevamSuresi.inMilliseconds) {
      return null;
    }
    return (adimIndex: adim, sayaclar: sayaclar, zamanMs: zamanMs);
  } catch (_) {
    return null;
  }
}

Future<void> _saveTesbihatDurumu({
  required int adimIndex,
  required List<int> sayaclar,
  DateTime? simdi,
}) async {
  final prefs = await StorageService._getPrefs();
  final zamanMs = (simdi ?? DateTime.now()).millisecondsSinceEpoch;
  await prefs.setString(
    _kTesbihatDurum,
    jsonEncode({
      'adim': adimIndex,
      'sayaclar': sayaclar,
      'zaman': zamanMs,
    }),
  );
}

Future<void> _clearTesbihatDurumu() async {
  final prefs = await StorageService._getPrefs();
  await prefs.remove(_kTesbihatDurum);
}

Future<void> _saveZikir(String zikir) {
  return StorageService._zikirSiradaYaz(() async {
    final prefs = StorageService._prefs ?? await StorageService._getPrefs();
    await prefs.setString('zikir tipi', zikir);
  });
}

int _toplamZikir() {
  final prefs = StorageService._prefs;
  if (prefs == null) return 0;
  final kayitli = prefs.getInt(_kToplamZikir);
  if (kayitli != null) return kayitli;
  final mevcut = prefs.getInt('Zikir Sayisi') ?? 0;
  return mevcut;
}

Future<void> _saveToplamZikir(int toplam) {
  return StorageService._siradaYaz(() async {
    final prefs = await StorageService._getPrefs();
    await prefs.setInt(_kToplamZikir, toplam < 0 ? 0 : toplam);
  });
}
