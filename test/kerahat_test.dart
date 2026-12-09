import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik/kerahat_service.dart';

void main() {
  test('Kerahat calculation works properly', () {
    final vakitler = {
      'Fajr': '06:00',
      'Sunrise': '07:27',
      'Dhuhr': '12:44',
      'Asr': '15:26',
      'Maghrib': '17:51',
      'Isha': '19:13',
    };
    final kerahat = KerahatVakitleri.hesapla(vakitler);
    expect(kerahat.sabahBitis, '08:12');
    expect(kerahat.ogleBaslangic, '11:59');
    expect(kerahat.aksamBaslangic, '17:06');
  });

  test('Saat aritmetiği gece yarısını doğru aşar', () {
    expect(KerahatVakitleri.saatEkle('23:30', 45), '00:15');
    expect(KerahatVakitleri.saatEkle('00:10', -45), '23:25');
    expect(KerahatVakitleri.saatEkle('00:10', 0), '00:10');
  });

  test('Eksik vakitlerde boş değer döner', () {
    final kerahat = KerahatVakitleri.hesapla({'Sunrise': '06:00'});
    expect(kerahat.sabahBitis, '--:--');
    expect(kerahat.ogleBaslangic, '--:--');
    expect(kerahat.aksamBaslangic, '--:--');
  });

  test('Alternatif (küçük harfli) anahtarlar da desteklenir', () {
    final kerahat = KerahatVakitleri.hesapla({
      'gunes': '06:00',
      'ogle': '13:00',
      'aksam': '19:00',
    });
    expect(kerahat.sabahBitis, '06:45');
    expect(kerahat.ogleBaslangic, '12:15');
    expect(kerahat.aksamBaslangic, '18:15');
  });
}
