import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik/languages.dart';

void main() {
  test('Tüm diller aynı anahtar setine sahip ve boş değer yok', () {
    final referans = dilSozlugu['tr']!.keys.toSet();

    for (final giris in dilSozlugu.entries) {
      expect(
        giris.value.keys.toSet(),
        referans,
        reason: '${giris.key} dili eksik/fazla anahtar içeriyor',
      );
      for (final anahtar in giris.value.keys) {
        expect(
          giris.value[anahtar]!.trim(),
          isNotEmpty,
          reason: '${giris.key}.$anahtar boş',
        );
      }
    }

    expect(dilSozlugu.length, 18);
  });

  test('Dil listesindeki her kodun sözlüğü var', () {
    for (final kod in dunyaDilleriMap.keys) {
      expect(dilSozlugu.containsKey(kod), isTrue, reason: kod);
    }
  });

  test('ceviri bilinmeyen anahtarda anahtarı döndürür', () {
    LanguageManager.init('tr');
    expect(ceviri('olmayan_anahtar'), 'olmayan_anahtar');
  });

  test('Latin alfabesi kullanmayan dillerde İngilizce placeholder kalmamış', () {
    final en = dilSozlugu['en']!;
    for (final kod in ['ar', 'ru', 'kk', 'fa', 'ur']) {
      final sozluk = dilSozlugu[kod]!;
      for (final anahtar in en.keys) {
        expect(
          sozluk[anahtar],
          isNot(en[anahtar]),
          reason: '$kod.$anahtar İngilizce ile birebir aynı bırakılmış',
        );
      }
    }
  });
}
