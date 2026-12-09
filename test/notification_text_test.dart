import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/vakit_bildirim_metni.dart';

void main() {
  tearDown(() => LanguageManager.init('tr'));

  test('İmsak ve güneş doğuşu bildirimlerinde "namazı" geçmez', () {
    LanguageManager.init('tr');

    expect(vakitBildirimBasligi(0), contains('İmsak'));
    expect(vakitBildirimBasligi(0), isNot(contains('namazı')));

    expect(vakitBildirimBasligi(1), contains('Güneş'));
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
    expect(vakitBildirimBasligi(1), contains('sun'));
    expect(vakitBildirimBasligi(3).toLowerCase(), contains('prayer'));
    expect(vakitBildirimGovdesi(3, '15:26'), contains('15:26'));
  });

  test('Bildirim gövdesi vakit adı ve saati içerir', () {
    LanguageManager.init('tr');
    expect(vakitBildirimGovdesi(0, '06:00'), 'İmsak • 06:00');
  });
}
