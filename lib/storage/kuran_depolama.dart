part of '../storage_service.dart';

const String _kKuranDevam = 'kuran_devam';
const String _kIngilizceKuranSonSayfa = 'ingilizce_kuran_son_sayfa';
const String _kArapcaKuranSonSayfa = 'arapca_kuran_son_sayfa';
const String _kKuranYerImleri = 'kuran_yer_imleri';
const String _kIngilizceKuranYerImleri = 'ingilizce_kuran_yer_imleri';
const String _kArapcaKuranYerImleri = 'arapca_kuran_yer_imleri';

Future<int> _loadKuranSayfa() async {
  final prefs = await StorageService._getPrefs();
  return prefs.getInt('kuran_son_sayfa') ?? 0;
}

Future<void> _saveKuranSayfa(int sayfa) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setInt('kuran_son_sayfa', sayfa);
}

Future<int> _loadIngilizceKuranSayfa() async {
  final prefs = await StorageService._getPrefs();
  return prefs.getInt(_kIngilizceKuranSonSayfa) ?? 0;
}

Future<void> _saveIngilizceKuranSayfa(int sayfa) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setInt(_kIngilizceKuranSonSayfa, sayfa);
}

Future<int> _loadArapcaKuranSayfa() async {
  final prefs = await StorageService._getPrefs();
  return prefs.getInt(_kArapcaKuranSonSayfa) ?? 0;
}

Future<void> _saveArapcaKuranSayfa(int sayfa) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setInt(_kArapcaKuranSonSayfa, sayfa);
}

List<int> _yerImleriSyncAnahtarla(String anahtar) {
  final ham = StorageService._prefs?.getStringList(anahtar);
  if (ham == null || ham.isEmpty) return <int>[];
  final benzersiz = <int>{};
  for (final s in ham) {
    final deger = int.tryParse(s);
    if (deger != null) benzersiz.add(deger);
  }
  return benzersiz.toList()..sort();
}

Future<void> _saveYerImleriAnahtarla(
  String anahtar,
  List<int> sayfalar,
) async {
  final prefs = await StorageService._getPrefs();
  final temiz = sayfalar.toSet().toList()..sort();
  await prefs.setStringList(
    anahtar,
    [for (final e in temiz) '$e'],
  );
}

Future<bool> _yerImiDegistirAnahtarla(
  String anahtar,
  int sayfa,
) {
  return StorageService._siradaYaz(() async {
    await StorageService._getPrefs();
    final liste = _yerImleriSyncAnahtarla(anahtar);
    final vardi = liste.remove(sayfa);
    if (!vardi) liste.add(sayfa);
    await _saveYerImleriAnahtarla(anahtar, liste);
    return !vardi;
  });
}

List<int> _kuranYerImleriSync() => _yerImleriSyncAnahtarla(_kKuranYerImleri);

Future<void> _saveKuranYerImleri(List<int> sayfalar) =>
    StorageService._siradaYaz(
      () => _saveYerImleriAnahtarla(_kKuranYerImleri, sayfalar),
    );

Future<bool> _kuranYerImiDegistir(int sayfa) =>
    _yerImiDegistirAnahtarla(_kKuranYerImleri, sayfa);

List<int> _ingilizceKuranYerImleriSync() =>
    _yerImleriSyncAnahtarla(_kIngilizceKuranYerImleri);

Future<void> _saveIngilizceKuranYerImleri(List<int> sayfalar) =>
    StorageService._siradaYaz(
      () => _saveYerImleriAnahtarla(_kIngilizceKuranYerImleri, sayfalar),
    );

Future<bool> _ingilizceKuranYerImiDegistir(int sayfa) =>
    _yerImiDegistirAnahtarla(_kIngilizceKuranYerImleri, sayfa);

List<int> _arapcaKuranYerImleriSync() =>
    _yerImleriSyncAnahtarla(_kArapcaKuranYerImleri);

Future<void> _saveArapcaKuranYerImleri(List<int> sayfalar) =>
    StorageService._siradaYaz(
      () => _saveYerImleriAnahtarla(_kArapcaKuranYerImleri, sayfalar),
    );

Future<bool> _arapcaKuranYerImiDegistir(int sayfa) =>
    _yerImiDegistirAnahtarla(_kArapcaKuranYerImleri, sayfa);
