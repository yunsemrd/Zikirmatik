import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik/hicri_takvim.dart';
import 'package:zikirmatik/ramazan_page.dart';
import 'package:zikirmatik/storage_service.dart';

void main() {
  setUp(() async {
    StorageService.debugReset();
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
  });

  test('Ramazan geçtikten sonra (hicri ay > 9) sonraki yılın Ramazan tarihi döner',
      () {
    const sevval = HicriTarih(gun: 5, ay: 10, yil: 1447);
    final donem = ramazanDonemiHesapla(sevval);

    expect(donem.ramazanAyinda, isFalse);
    expect(donem.yil, 1448);
    expect(donem.baslangic,
        kaydirmaliMiladiTariheCevir(const HicriTarih(gun: 1, ay: 9, yil: 1448)));
    expect(donem.gunSayisi, inInclusiveRange(29, 30));
  });

  test('Ramazan öncesi ve içinde doğru hicri yılı ve gün sayısı hesaplanır',
      () async {
    await StorageService.saveHicriKaydirma(2);

    const saban = HicriTarih(gun: 15, ay: 8, yil: 1448);
    final oncesi = ramazanDonemiHesapla(saban);
    expect(oncesi.ramazanAyinda, isFalse);
    expect(oncesi.yil, 1448);
    expect(oncesi.gunSayisi, inInclusiveRange(29, 30));

    const ramazan = HicriTarih(gun: 10, ay: 9, yil: 1448);
    final icinde = ramazanDonemiHesapla(ramazan);
    expect(icinde.ramazanAyinda, isTrue);
    expect(icinde.yil, 1448);
    expect(icinde.baslangic, oncesi.baslangic);
    expect(icinde.gunSayisi, inInclusiveRange(29, 30));
  });

  test('Resmi hicri 1 gün erken veya geç olduğunda bugun dönem içinde kalır', () {
    const birRamazan = HicriTarih(gun: 1, ay: 9, yil: 1447);
    final aritmetikBaslangic = kaydirmaliMiladiTariheCevir(birRamazan);

    for (final fark in [-1, 1]) {
      final bugun = DateTime(
        aritmetikBaslangic.year,
        aritmetikBaslangic.month,
        aritmetikBaslangic.day + fark,
      );
      final donem = ramazanDonemiHesapla(birRamazan, bugun: bugun);

      expect(!donem.baslangic.isAfter(bugun), isTrue);
      expect(bugun.isBefore(donem.bayram), isTrue);
      expect(
        DateTime(
          donem.baslangic.year,
          donem.baslangic.month,
          donem.baslangic.day + (birRamazan.gun - 1),
        ),
        bugun,
      );
      expect(donem.gunSayisi, greaterThanOrEqualTo(birRamazan.gun));
    }

    const otuzRamazan = HicriTarih(gun: 30, ay: 9, yil: 1447);
    for (final fark in [28, 30]) {
      final bugun = DateTime(
        aritmetikBaslangic.year,
        aritmetikBaslangic.month,
        aritmetikBaslangic.day + fark,
      );
      final donem = ramazanDonemiHesapla(otuzRamazan, bugun: bugun);

      expect(!donem.baslangic.isAfter(bugun), isTrue);
      expect(bugun.isBefore(donem.bayram), isTrue);
      expect(
        DateTime(
          donem.baslangic.year,
          donem.baslangic.month,
          donem.baslangic.day + (otuzRamazan.gun - 1),
        ),
        bugun,
      );
      expect(donem.gunSayisi, greaterThanOrEqualTo(otuzRamazan.gun));
    }
  });
}
