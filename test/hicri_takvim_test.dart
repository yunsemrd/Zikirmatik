import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/hicri_takvim.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/storage_service.dart';

void main() {
  tearDown(() {
    StorageService.debugReset();
    LanguageManager.init('tr');
  });

  test('Bilinen bir tarih doğru hicri yıla düşer', () {
    final hicri = hicriTariheCevir(DateTime(2026, 11, 12));
    expect(hicri.yil, 1448);
    expect(hicri.ay, inInclusiveRange(1, 12));
    expect(hicri.gun, inInclusiveRange(1, 30));
  });

  test('Ay ve gün her zaman geçerli aralıkta', () {
    for (var ay = 1; ay <= 12; ay++) {
      final hicri = hicriTariheCevir(DateTime(2026, ay, 15));
      expect(hicri.ay, inInclusiveRange(1, 12));
      expect(hicri.gun, inInclusiveRange(1, 30));
      expect(hicri.yil, greaterThan(1430));
      expect(hicri.ayAdi, isNotEmpty);
      expect(hicri.metin, contains('${hicri.yil}'));
    }
  });

  test('Hicri yıl miladi yıldan ileridir ve zamanla artar', () {
    final ilk = hicriTariheCevir(DateTime(2026, 1, 1));
    final son = hicriTariheCevir(DateTime(2026, 12, 31));
    expect(ilk.yil, greaterThanOrEqualTo(1447));
    expect(son.yil, greaterThanOrEqualTo(ilk.yil));
  });

  test('Sayısal kısa metin iki haneli ay içerir', () {
    final hicri = hicriTariheCevir(DateTime(2026, 11, 12));
    final parcalar = hicri.kisaMetin.split('.');
    expect(parcalar.length, 3);
    expect(parcalar[1].length, 2);
  });

  test('Hicri ay adı seçili dilde gösterilir', () {
    const ramazan = HicriTarih(gun: 1, ay: 9, yil: 1448);

    LanguageManager.init('tr');
    expect(ramazan.ayAdi, 'Ramazan');
    expect(ramazan.metin, '1 Ramazan 1448');

    LanguageManager.init('en');
    expect(ramazan.ayAdi, 'Ramadan');

    LanguageManager.init('ar');
    expect(ramazan.ayAdi, 'رمضان');
  });

  test('Kaydırmalı hicri ve miladi dönüşüm birbiriyle tutarlıdır', () async {
    for (final kaydirma in const [-2, -1, 0, 1, 2]) {
      StorageService.debugReset();
      SharedPreferences.setMockInitialValues({});
      await StorageService.init();
      await StorageService.saveHicriKaydirma(kaydirma);

      const hedefHicri = HicriTarih(gun: 1, ay: 9, yil: 1448);
      final miladi = kaydirmaliMiladiTariheCevir(hedefHicri);
      final geriHicri = kaydirmaliHicriTariheCevir(miladi);

      expect(geriHicri.gun, hedefHicri.gun);
      expect(geriHicri.ay, hedefHicri.ay);
      expect(geriHicri.yil, hedefHicri.yil);
    }
  });

  test('Bugün için resmi hicri tarih varsa doğrudan o kullanılır', () async {
    StorageService.debugReset();
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    await StorageService.saveHicriKaydirma(1);

    final simdi = DateTime(2026, 6, 15, 12);
    final bugun = StorageService.gunAnahtari(simdi);
    await StorageService.saveResmiHicri(
      iso: bugun,
      gun: 3,
      ay: 9,
      yil: 1448,
    );

    final hicri = bugunHicri(referansTarih: simdi);
    expect(hicri.gun, 3);
    expect(hicri.ay, 9);
    expect(hicri.yil, 1448);
    expect(hicri.metin, '3 Ramazan 1448');
  });

  test('Resmi hicri tarih bugüne ait değilse matematiksel hesap kullanılır',
      () async {
    StorageService.debugReset();
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();

    final simdi = DateTime(2026, 6, 15, 12);
    final dun = StorageService.gunAnahtari(
      simdi.subtract(const Duration(days: 1)),
    );
    await StorageService.saveResmiHicri(iso: dun, gun: 3, ay: 9, yil: 1448);

    expect(
      bugunHicri(referansTarih: simdi).metin,
      kaydirmaliHicriTariheCevir(simdi).metin,
    );
  });

  test('Hicri gün düzeltmesi matematiksel hesaba uygulanır', () async {
    StorageService.debugReset();
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();

    await StorageService.saveHicriKaydirma(1);
    final simdi = DateTime(2026, 6, 15, 12);
    final yarin = simdi.add(const Duration(days: 1));
    expect(
      kaydirmaliHicriTariheCevir(simdi).kisaMetin,
      hicriTariheCevir(yarin).kisaMetin,
    );
  });

  test('2026-01-01 ile 2027-06-01 arası hicri tarihler benzersiz ve sıralı ilerler',
      () {
    final gorulenler = <String>{};
    HicriTarih? onceki;
    var gun = DateTime(2026, 1, 1);
    final bitis = DateTime(2027, 6, 1);

    while (!gun.isAfter(bitis)) {
      final hicri = hicriTariheCevir(gun);
      expect(hicri.gun, inInclusiveRange(1, 30));
      expect(hicri.ay, inInclusiveRange(1, 12));
      expect(
        gorulenler.add(hicri.kisaMetin),
        isTrue,
        reason: 'Tekrarlanan hicri tarih: ${hicri.kisaMetin} (${gun.toIso8601String()})',
      );
      if (onceki != null) {
        final ayniAySonrakiGun = hicri.yil == onceki.yil &&
            hicri.ay == onceki.ay &&
            hicri.gun == onceki.gun + 1;
        final sonrakiAyIlkGun = hicri.yil == onceki.yil &&
            hicri.ay == onceki.ay + 1 &&
            hicri.gun == 1;
        final sonrakiYilIlkGun = hicri.yil == onceki.yil + 1 &&
            onceki.ay == 12 &&
            hicri.ay == 1 &&
            hicri.gun == 1;
        expect(
          ayniAySonrakiGun || sonrakiAyIlkGun || sonrakiYilIlkGun,
          isTrue,
          reason:
              'Beklenmeyen geçiş: ${onceki.metin} -> ${hicri.metin} (${gun.toIso8601String()})',
        );
      }
      onceki = hicri;
      gun = DateTime(gun.year, gun.month, gun.day + 1);
    }
  });

  test('Resmi Ramazan dönemi sınır tarihleri doğru çevrilir ve geri dönüşür', () {
    LanguageManager.init('tr');
    final beklenenler = <DateTime, String>{
      DateTime(2026, 2, 17): '29 Şaban 1447',
      DateTime(2026, 2, 18): '30 Şaban 1447',
      DateTime(2026, 2, 19): '1 Ramazan 1447',
      DateTime(2026, 3, 19): '29 Ramazan 1447',
      DateTime(2026, 3, 20): '1 Şevval 1447',
      DateTime(2027, 2, 8): '1 Ramazan 1448',
      DateTime(2027, 3, 8): '29 Ramazan 1448',
      DateTime(2027, 3, 9): '1 Şevval 1448',
      DateTime(2027, 4, 7): '30 Şevval 1448',
      DateTime(2027, 4, 8): '1 Zilkade 1448',
    };

    for (final entry in beklenenler.entries) {
      final hicri = hicriTariheCevir(entry.key);
      expect(hicri.metin, entry.value);
      expect(miladiTariheCevir(hicri), entry.key);
    }
  });
}
