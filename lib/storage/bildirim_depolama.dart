part of '../storage_service.dart';

const String _kKapaliVakitler = 'kapali_vakitler';
const String _kSessizSaatler = 'sessiz_saatler';
const String _kSessizBaslangic = 'sessiz_baslangic';
const String _kSessizBitis = 'sessiz_bitis';
const String _kVakitHatirlatma = 'vakit_hatirlatma_dk';
const String _kBugunSessiz = 'bugun_sessiz_vakitler';
const String _kVakitHatirlatmalari = 'vakit_hatirlatmalari';
const String _kEzanSesModu = 'ezan_ses_modu';
const String _kCumaBildirimi = 'cuma_bildirimi';
const String _kGununDuasiBildirim = 'gunun_duasi_bildirim';
const String _kGununDuasiSaat = 'gunun_duasi_saat';

Set<int> _kapaliVakitlerSync() {
  final ham = StorageService._prefs?.getStringList(_kKapaliVakitler);
  if (ham == null || ham.isEmpty) return <int>{};
  final sonuc = <int>{};
  for (final oge in ham) {
    final i = int.tryParse(oge);
    if (i != null && i >= 0 && i < 6) sonuc.add(i);
  }
  return sonuc;
}

Future<void> _saveKapaliVakitler(Set<int> kapali) async {
  final liste = [
    for (final i in Set<int>.of(kapali))
      if (i >= 0 && i < 6) i,
  ]..sort();
  final prefs = await StorageService._getPrefs();
  await prefs.setStringList(
    _kKapaliVakitler,
    [for (final e in liste) '$e'],
  );
}

bool _sessizSaatlerAcik() =>
    StorageService._prefs?.getBool(_kSessizSaatler) ?? false;

Future<void> _saveSessizSaatler(bool acik) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setBool(_kSessizSaatler, acik);
}

int _sessizBaslangicDakika() =>
    (StorageService._prefs?.getInt(_kSessizBaslangic) ??
            StorageService.varsayilanSessizBaslangic)
        .clamp(0, 1439);

int _sessizBitisDakika() =>
    (StorageService._prefs?.getInt(_kSessizBitis) ??
            StorageService.varsayilanSessizBitis)
        .clamp(0, 1439);

Future<void> _saveSessizAraligi(int baslangic, int bitis) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setInt(_kSessizBaslangic, baslangic.clamp(0, 1439));
  await prefs.setInt(_kSessizBitis, bitis.clamp(0, 1439));
}

int _vakitHatirlatmaDakika() =>
    (StorageService._prefs?.getInt(_kVakitHatirlatma) ?? 10).clamp(0, 120);

Future<void> _saveVakitHatirlatmaDakika(int dakika) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setInt(_kVakitHatirlatma, dakika.clamp(0, 120));
}

Set<int> _bugunSessizVakitler({String? gunIso}) {
  final ham = StorageService._prefs?.getStringList(_kBugunSessiz);
  if (ham == null || ham.isEmpty) return <int>{};
  final bugun = (gunIso != null && gunIso.isNotEmpty)
      ? gunIso
      : StorageService.gunAnahtari(DateTime.now());
  final sonuc = <int>{};
  for (final kayit in ham) {
    final parca = kayit.split(':');
    if (parca.length != 2 || parca[0] != bugun) continue;
    final index = int.tryParse(parca[1]);
    if (index != null && index >= 0 && index < 6) sonuc.add(index);
  }
  return sonuc;
}

Future<void> _vakitSessizeAl(int index, {String? gunIso}) {
  if (index < 0 || index >= 6) return Future<void>.value();
  return StorageService._siradaYaz(() async {
    final prefs = await StorageService._getPrefs();
    final hedef = (gunIso != null && gunIso.isNotEmpty)
        ? gunIso
        : StorageService.gunAnahtari(DateTime.now());
    final hedefTarih = _isoTarihCoz(hedef);
    final altSinirIso = hedefTarih == null
        ? hedef
        : StorageService.gunAnahtari(
            DateTime.utc(
              hedefTarih.year,
              hedefTarih.month,
              hedefTarih.day - 1,
            ),
          );
    final kayitlar = <String>{};
    final mevcutListe = prefs.getStringList(_kBugunSessiz) ?? const [];
    for (final kayit in mevcutListe) {
      final parca = kayit.split(':');
      if (parca.length != 2) continue;
      final tarih = parca[0];
      final vakit = int.tryParse(parca[1]);
      if (vakit == null || vakit < 0 || vakit >= 6) continue;
      if (!_gecerliIsoTarihi(tarih)) continue;
      if (tarih.compareTo(altSinirIso) < 0) continue;
      kayitlar.add('$tarih:$vakit');
    }
    kayitlar.add('$hedef:$index');
    await prefs.setStringList(
      _kBugunSessiz,
      kayitlar.toList()..sort(),
    );
  });
}

Map<int, int> _vakitHatirlatmalariSync() {
  final ham = StorageService._prefs?.getStringList(_kVakitHatirlatmalari);
  if (ham == null || ham.isEmpty) return <int, int>{};
  final sonuc = <int, int>{};
  for (final kayit in ham) {
    final parca = kayit.split(':');
    if (parca.length != 2) continue;
    final index = int.tryParse(parca[0]);
    final dakika = int.tryParse(parca[1]);
    if (index == null || dakika == null) continue;
    if (index < 0 || index >= 6) continue;
    sonuc[index] = dakika.clamp(0, 120);
  }
  return sonuc;
}

Future<void> _vakitHatirlatmalariniYaz(Map<int, int> degerler) async {
  final prefs = await StorageService._getPrefs();
  final kayitlar = [
    for (final e in degerler.entries)
      if (e.key >= 0 && e.key < 6) '${e.key}:${e.value.clamp(0, 120)}',
  ]..sort();
  await prefs.setStringList(_kVakitHatirlatmalari, kayitlar);
}

Future<void> _saveVakitHatirlatmalari(Map<int, int> degerler) =>
    StorageService._siradaYaz(() => _vakitHatirlatmalariniYaz(degerler));

int _vakitHatirlatmaDakikaFor(int index) {
  if (index < 0 || index >= 6) return _vakitHatirlatmaDakika();
  final ham = StorageService._prefs?.getStringList(_kVakitHatirlatmalari);
  if (ham == null || ham.isEmpty) return _vakitHatirlatmaDakika();
  for (final kayit in ham) {
    final parca = kayit.split(':');
    if (parca.length != 2) continue;
    if (int.tryParse(parca[0]) == index) {
      final dakika = int.tryParse(parca[1]);
      if (dakika != null) return dakika.clamp(0, 120);
    }
  }
  return _vakitHatirlatmaDakika();
}

Future<void> _saveVakitHatirlatmaFor(int index, int dakika) {
  if (index < 0 || index >= 6) return Future<void>.value();
  return StorageService._siradaYaz(() async {
    await StorageService._getPrefs();
    final degerler = _vakitHatirlatmalariSync();
    degerler[index] = dakika.clamp(0, 120);
    await _vakitHatirlatmalariniYaz(degerler);
  });
}

Future<void> _vakitHatirlatmalariniTemizle() {
  return StorageService._siradaYaz(() async {
    final prefs = await StorageService._getPrefs();
    await prefs.remove(_kVakitHatirlatmalari);
  });
}

bool _cumaBildirimi() => StorageService._prefs?.getBool(_kCumaBildirimi) ?? true;

Future<void> _saveCumaBildirimi(bool acik) async {
  final prefs = await StorageService._getPrefs();
  await prefs.setBool(_kCumaBildirimi, acik);
}
