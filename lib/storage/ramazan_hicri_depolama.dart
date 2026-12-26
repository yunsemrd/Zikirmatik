part of '../storage_service.dart';

const String _kHicriKaydirma = 'hicri_kaydirma';
const String _kResmiHicri = 'resmi_hicri_tarih';
const String _kRamazanModu = 'ramazan_modu';
const String _kSahurAlarmi = 'ramazan_sahur_alarmi';
const String _kOrucGunleri = 'ramazan_oruc_gunleri';

final RegExp _isoTarihRegex = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

DateTime? _isoTarihCoz(String iso) {
  final eslesme = _isoTarihRegex.firstMatch(iso);
  if (eslesme == null) return null;
  final y = int.parse(eslesme.group(1)!);
  final m = int.parse(eslesme.group(2)!);
  final d = int.parse(eslesme.group(3)!);
  if (m < 1 || m > 12 || d < 1 || d > 31) return null;
  final tarih = DateTime.utc(y, m, d);
  if (tarih.year != y || tarih.month != m || tarih.day != d) {
    return null;
  }
  return tarih;
}

bool _gecerliIsoTarihi(String iso) => _isoTarihCoz(iso) != null;

int _hicriKaydirma() => StorageService._prefs?.getInt(_kHicriKaydirma) ?? 0;

Future<void> _saveHicriKaydirma(int gun) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setInt(_kHicriKaydirma, gun.clamp(-2, 2));
}

bool _gecerliHicriParcasi(int? gun, int? ay, int? yil) {
  if (gun == null || ay == null || yil == null) return false;
  return gun >= 1 &&
      gun <= 30 &&
      ay >= 1 &&
      ay <= 12 &&
      yil >= 1300 &&
      yil <= 1600;
}

({String iso, int gun, int ay, int yil, String? sehir})? _resmiHicri() {
  final ham = StorageService._prefs?.getString(_kResmiHicri);
  if (ham == null || ham.isEmpty) return null;
  final parca = ham.split('|');
  if ((parca.length != 4 && parca.length != 5) || !_gecerliIsoTarihi(parca[0])) {
    return null;
  }
  final gun = int.tryParse(parca[1]);
  final ay = int.tryParse(parca[2]);
  final yil = int.tryParse(parca[3]);
  if (!_gecerliHicriParcasi(gun, ay, yil)) return null;
  final sehirHam = parca.length == 5 ? parca[4].trim() : '';
  return (
    iso: parca[0],
    gun: gun!,
    ay: ay!,
    yil: yil!,
    sehir: sehirHam.isEmpty ? null : sehirHam,
  );
}

Future<void> _saveResmiHicri({
  required String iso,
  required int gun,
  required int ay,
  required int yil,
  String? sehir,
}) async {
  if (!_gecerliIsoTarihi(iso) || !_gecerliHicriParcasi(gun, ay, yil)) return;
  final prefs = await StorageService._getPrefs();
  final temizSehir = sehir?.replaceAll('|', ' ').trim() ?? '';
  final deger = temizSehir.isEmpty
      ? '$iso|$gun|$ay|$yil'
      : '$iso|$gun|$ay|$yil|$temizSehir';
  await prefs.setString(_kResmiHicri, deger);
}

bool _ramazanModu() => StorageService._prefs?.getBool(_kRamazanModu) ?? false;

Future<void> _saveRamazanModu(bool acik) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setBool(_kRamazanModu, acik);
}

bool _sahurAlarmi() => StorageService._prefs?.getBool(_kSahurAlarmi) ?? false;

Future<void> _saveSahurAlarmi(bool acik) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setBool(_kSahurAlarmi, acik);
}

Set<String> _orucGunleriSync() {
  final ham = StorageService._prefs?.getStringList(_kOrucGunleri);
  if (ham == null || ham.isEmpty) return <String>{};
  return {
    for (final e in ham)
      if (e.isNotEmpty) e,
  };
}

Future<void> _orucDurumuDegistir(DateTime gun) {
  return StorageService._siradaYaz(() async {
    final prefs = await StorageService._getPrefs();
    final anahtar = StorageService.gunAnahtari(gun);
    final gunler = _orucGunleriSync();
    if (!gunler.remove(anahtar)) gunler.add(anahtar);
    await prefs.setStringList(_kOrucGunleri, gunler.toList()..sort());
  });
}
