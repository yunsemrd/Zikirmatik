library;

import 'package:flutter/foundation.dart';

import 'languages.dart';
import 'storage_service.dart';

class HicriTarih {
  final int gun;
  final int ay;
  final int yil;

  const HicriTarih({required this.gun, required this.ay, required this.yil});

  String get ayAdi => ceviri('hicri_ay_$ay');

  String get metin => '$gun $ayAdi $yil';

  String get kisaMetin => '$gun.${ay.toString().padLeft(2, '0')}.$yil';

  @override
  String toString() => metin;
}

class ResmiRamazanDonemi {
  final int hicriYil;
  final DateTime baslangic;
  final int gunSayisi;

  ResmiRamazanDonemi({
    required this.hicriYil,
    required this.baslangic,
    required this.gunSayisi,
  });

  DateTime get bayram =>
      DateTime(baslangic.year, baslangic.month, baslangic.day + gunSayisi);
}

final Map<int, ResmiRamazanDonemi> resmiRamazanDonemleri = {
  1447: ResmiRamazanDonemi(
    hicriYil: 1447,
    baslangic: DateTime(2026, 2, 19),
    gunSayisi: 29,
  ),
  1448: ResmiRamazanDonemi(
    hicriYil: 1448,
    baslangic: DateTime(2027, 2, 8),
    gunSayisi: 29,
  ),
  1449: ResmiRamazanDonemi(
    hicriYil: 1449,
    baslangic: DateTime(2028, 1, 28),
    gunSayisi: 29,
  ),
  1450: ResmiRamazanDonemi(
    hicriYil: 1450,
    baslangic: DateTime(2029, 1, 16),
    gunSayisi: 29,
  ),
  1451: ResmiRamazanDonemi(
    hicriYil: 1451,
    baslangic: DateTime(2030, 1, 5),
    gunSayisi: 30,
  ),
};

@visibleForTesting
ResmiRamazanDonemi? resmiRamazanDonemi(int hicriYil) =>
    resmiRamazanDonemleri[hicriYil];

int _gunFarki(DateTime once, DateTime sonra) => DateTime.utc(
      sonra.year,
      sonra.month,
      sonra.day,
    )
        .difference(DateTime.utc(once.year, once.month, once.day))
        .inDays;

HicriTarih hicriTariheCevir(DateTime miladi) {
  for (final donem in resmiRamazanDonemleri.values) {
    final sabanBaslangic = _taberiMiladiTariheCevir(
      HicriTarih(gun: 1, ay: 8, yil: donem.hicriYil),
    );
    final resmiBaslangic = donem.baslangic;
    final resmiBayram = donem.bayram;
    final zilkadeBaslangic = _taberiMiladiTariheCevir(
      HicriTarih(gun: 1, ay: 11, yil: donem.hicriYil),
    );
    if (_gunFarki(sabanBaslangic, miladi) >= 0 &&
        _gunFarki(miladi, resmiBaslangic) > 0) {
      return HicriTarih(
        gun: _gunFarki(sabanBaslangic, miladi) + 1,
        ay: 8,
        yil: donem.hicriYil,
      );
    }
    if (_gunFarki(resmiBaslangic, miladi) >= 0 &&
        _gunFarki(miladi, resmiBayram) > 0) {
      return HicriTarih(
        gun: _gunFarki(resmiBaslangic, miladi) + 1,
        ay: 9,
        yil: donem.hicriYil,
      );
    }
    if (_gunFarki(resmiBayram, miladi) >= 0 &&
        _gunFarki(miladi, zilkadeBaslangic) > 0) {
      return HicriTarih(
        gun: _gunFarki(resmiBayram, miladi) + 1,
        ay: 10,
        yil: donem.hicriYil,
      );
    }
  }
  return _taberiHicriTariheCevir(miladi);
}

HicriTarih _taberiHicriTariheCevir(DateTime miladi) =>
    _jdnHicriTariheCevir(_gregoryenJdn(miladi.year, miladi.month, miladi.day));

HicriTarih _jdnHicriTariheCevir(int jdn) {
  final l0 = jdn - 1948440 + 10632;
  final n = (l0 - 1) ~/ 10631;
  var l = l0 - 10631 * n + 354;

  final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
      (l ~/ 5670) * ((43 * l) ~/ 15238);

  l = l -
      ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
      (j ~/ 16) * ((15238 * j) ~/ 43) +
      29;

  final ay = (24 * l) ~/ 709;
  final gun = l - (709 * ay) ~/ 24;
  final yil = 30 * n + j - 30;

  return HicriTarih(gun: gun, ay: ay, yil: yil);
}

int _hicriJdn(HicriTarih hicri) => (11 * hicri.yil + 3) ~/ 30 +
    354 * hicri.yil +
    30 * hicri.ay -
    (hicri.ay - 1) ~/ 2 +
    hicri.gun +
    1948440 -
    385;

DateTime miladiTariheCevir(HicriTarih hicri) {
  final baz = _taberiMiladiTariheCevir(hicri);
  for (final fark in const [0, -1, 1, -2, 2]) {
    final aday = DateTime(baz.year, baz.month, baz.day + fark);
    final hedef = hicriTariheCevir(aday);
    if (hedef.gun == hicri.gun &&
        hedef.ay == hicri.ay &&
        hedef.yil == hicri.yil) {
      return aday;
    }
  }
  return baz;
}

DateTime _taberiMiladiTariheCevir(HicriTarih hicri) {
  final jdn = _hicriJdn(hicri);

  final int b;
  final int c;
  if (jdn > 2299160) {
    final a = jdn + 32044;
    b = (4 * a + 3) ~/ 146097;
    c = a - (146097 * b) ~/ 4;
  } else {
    b = 0;
    c = jdn + 32044;
  }
  final d = (4 * c + 3) ~/ 1461;
  final e = c - (1461 * d) ~/ 4;
  final m = (5 * e + 2) ~/ 153;

  final gun = e - (153 * m + 2) ~/ 5 + 1;
  final ay = m + 3 - 12 * (m ~/ 10);
  final yil = 100 * b + d - 4800 + (m ~/ 10);
  return DateTime(yil, ay, gun);
}

HicriTarih kaydirmaliHicriTariheCevir(DateTime miladi) {
  final kaydirma = StorageService.hicriKaydirma();
  final tarih = DateTime(miladi.year, miladi.month, miladi.day + kaydirma);
  return hicriTariheCevir(tarih);
}

String _sehirNormalle(String deger) => deger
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
    .replaceAll('ç', 'c')
    .trim()
    .toUpperCase();

HicriTarih bugunHicri({DateTime? referansTarih, String? sehir}) {
  final bugun = referansTarih ?? DateTime.now();
  final resmi = StorageService.resmiHicri();
  if (resmi != null && resmi.iso == StorageService.gunAnahtari(bugun)) {
    final resmiSehir = resmi.sehir;
    final hedefSehir =
        (sehir ?? StorageService.loadAllSync()['city'] as String?)?.trim();
    final sehirUyumlu =
        resmiSehir == null ||
        resmiSehir.isEmpty ||
        hedefSehir == null ||
        hedefSehir.isEmpty ||
        hedefSehir == StorageService.varsayilanSehir ||
        _sehirNormalle(resmiSehir) == _sehirNormalle(hedefSehir);
    if (sehirUyumlu) {
      return HicriTarih(gun: resmi.gun, ay: resmi.ay, yil: resmi.yil);
    }
  }
  return kaydirmaliHicriTariheCevir(bugun);
}

DateTime kaydirmaliMiladiTariheCevir(HicriTarih hicri) {
  final kaydirma = StorageService.hicriKaydirma();
  final baz = miladiTariheCevir(hicri);
  return DateTime(baz.year, baz.month, baz.day - kaydirma);
}

int _gregoryenJdn(int yil, int ay, int gun) {
  final a = (14 - ay) ~/ 12;
  final y = yil + 4800 - a;
  final m = ay + 12 * a - 3;
  return gun +
      (153 * m + 2) ~/ 5 +
      365 * y +
      y ~/ 4 -
      y ~/ 100 +
      y ~/ 400 -
      32045;
}
