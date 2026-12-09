import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik/cities.dart';
import 'package:zikirmatik/prayer_service.dart';

String _normalize(String input) {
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

String _temizSehir(String sehir) {
  if (sehir.contains('(') && sehir.contains(')')) {
    return sehir.substring(sehir.indexOf('(') + 1, sehir.indexOf(')')).trim();
  }
  return sehir.trim();
}

void main() {
  test('Türkiye 81 il içerir ve tekrar yok', () {
    expect(turkiyeSehirleri.length, 81);
    expect(turkiyeSehirleri.toSet().length, 81);
  });

  test('Dünya şehirleri ülkelere dağıtılmış ve tekrarsız', () {
    final hepsi = <String>[];
    for (final ulke in dunyaUlkeleri) {
      expect(ulke.sehirler, isNotEmpty, reason: ulke.ad);
      hepsi.addAll(ulke.sehirler);
    }

    expect(hepsi.length, 45);
    expect(hepsi.toSet().length, hepsi.length, reason: 'Tekrar eden şehir var');
    expect(dunyaSehirleri, hepsi);
    expect(tumSehirler.length, 81 + 45);
    expect(tumSehirler.toSet().length, tumSehirler.length);
  });

  test('Her dünya şehri tek bir ülkeye bağlı', () {
    for (final sehir in dunyaSehirleri) {
      expect(ulkeBul(sehir), isNotNull, reason: sehir);
    }

    expect(ulkeBul('DÜZCE'), isNull);
    expect(ulkeBul('41.00, 29.00'), isNull);
  });

  test('Kıtalar boş değil ve sıra listesi tam', () {
    for (final kita in Kita.values) {
      expect(
        dunyaUlkeleri.where((ulke) => ulke.kita == kita),
        isNotEmpty,
        reason: kita.name,
      );
    }

    expect(kitaSirasi.toSet(), Kita.values.toSet());
  });

  test('Ülke ada göre bulunabiliyor', () {
    expect(ulkeAdBul('ALMANYA (GERMANY)')?.sehirler, contains('BERLİN'));
    expect(ulkeAdBul('olmayan ülke'), isNull);
    expect(ulkeAdBul(null), isNull);
    expect(ulkeAdBul(''), isNull);
  });

  test('Vakit servisi tüm dünya şehirlerini tanıyor', () {
    for (final sehir in dunyaSehirleri) {
      final anahtar = _normalize(_temizSehir(sehir));
      expect(
        PrayerService.dunyaUlkeleri.containsKey(anahtar),
        isTrue,
        reason: '$sehir ($anahtar) ülke haritasında yok',
      );
    }
  });
}
