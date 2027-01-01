import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/vakit_bildirim_metni.dart';

void main() {
  tearDown(() => LanguageManager.init('tr'));

  test('İmsak ve güneş doğuşu bildirimlerinde "namazı" geçmez', () {
    LanguageManager.init('tr');

    expect(vakitBildirimBasligi(0), contains('İmsak'));
    expect(vakitBildirimBasligi(0), isNot(contains('namazı')));

    expect(vakitBildirimBasligi(1), contains('kerahat'));
    expect(vakitBildirimBasligi(1), isNot(contains('Güneş')));
    expect(vakitBildirimBasligi(1), isNot(contains('doğdu')));
    expect(vakitBildirimBasligi(1), isNot(contains('namazı')));
  });

  test('Gerçek namaz vakitlerinde vakit adı + namaz kalıbı kullanılır', () {
    LanguageManager.init('tr');

    expect(vakitBildirimBasligi(2), contains('Öğle'));
    expect(vakitBildirimBasligi(2), contains('namazı'));
    expect(vakitBildirimBasligi(5), contains('Yatsı'));
    expect(vakitBildirimBasligi(5), contains('namazı'));
  });

  test('İngilizce metinler doğru üretilir', () {
    LanguageManager.init('en');

    expect(vakitBildirimBasligi(0), 'Imsak time has begun. 🌙');
    expect(vakitBildirimBasligi(1), contains('Karahah'));
    expect(vakitBildirimBasligi(1).toLowerCase(), isNot(contains('sun')));
    expect(vakitBildirimBasligi(3).toLowerCase(), contains('prayer'));
    expect(vakitBildirimGovdesi(3, '15:26'), contains('15:26'));
  });

  test('Bildirim gövdesi vakit adı ve saati içerir', () {
    LanguageManager.init('tr');
    expect(vakitBildirimGovdesi(0, '06:00'), 'İmsak • \u206606:00\u2069');
  });

  test('Tüm desteklenen dillerde güneş vakti başlığı "güneş doğdu" içermez', () {
    const yasakliKaliplar = [
      'güneş doğdu',
      'sun has risen',
      'طلعت الشمس',
      'sonne ist aufgegangen',
      "soleil s'est levé",
      'солнце взошло',
      'günəş doğdu',
      'quyosh chiqdi',
      'күн шықты',
      'خورشید طلوع',
      'سورج طلوع',
      'matahari telah terbit',
      'sol ha salido',
      'sole è sorto',
      'zon is opgekomen',
      'sunce je izašlo',
      'dielli ka lindur',
    ];

    expect(dunyaDilleriMap.length, 18);

    for (final kod in dunyaDilleriMap.keys) {
      LanguageManager.init(kod);
      final baslik = vakitBildirimBasligi(1);
      expect(baslik.trim(), isNotEmpty, reason: 'Dil: $kod');
      final kucuk = baslik.toLowerCase();
      for (final kalip in yasakliKaliplar) {
        expect(
          kucuk.contains(kalip.toLowerCase()),
          isFalse,
          reason: 'Dil: $kod, Kalıp: $kalip, Başlık: $baslik',
        );
      }
    }
  });

  test('vakitHatirlatmaBasligi Türkçe için doğru ve fiilsiz başlık üretir', () {
    LanguageManager.init('tr');
    expect(vakitHatirlatmaBasligi(1), 'Sabah Kerahati');
    expect(vakitHatirlatmaBasligi(2), 'Öğle');

    for (var i = 0; i <= 5; i++) {
      final baslik = vakitHatirlatmaBasligi(i).toLowerCase();
      expect(baslik, isNot(contains('başladı')));
      expect(baslik, isNot(contains('geldi')));
    }
  });

  test('vakitHatirlatmaBasligi İngilizce için doğru ve fiilsiz başlık üretir', () {
    LanguageManager.init('en');
    expect(vakitHatirlatmaBasligi(1), 'Morning Karahah');
    expect(vakitHatirlatmaBasligi(2), 'Dhuhr');

    for (var i = 0; i <= 5; i++) {
      final baslik = vakitHatirlatmaBasligi(i).toLowerCase();
      expect(baslik, isNot(contains('begun')));
      expect(baslik, isNot(contains('come')));
    }
  });
}
