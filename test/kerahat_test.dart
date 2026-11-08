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
    expect(kerahat.sabahBitis, '08:12'); // 07:27 + 45 dk
    expect(kerahat.ogleBaslangic, '11:59'); // 12:44 - 45 dk
    expect(kerahat.aksamBaslangic, '17:06'); // 17:51 - 45 dk
  });
}
