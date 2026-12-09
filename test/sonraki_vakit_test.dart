import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:zikirmatik/sonraki_vakit.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  final vakitler = <String, dynamic>{
    'Fajr': '06:00',
    'Sunrise': '07:27',
    'Dhuhr': '12:44',
    'Asr': '15:26',
    'Maghrib': '17:51',
    'Isha': '19:13',
  };

  test('Gün ortasında bir sonraki vakit doğru bulunur', () {
    final sonraki =
        sonrakiVakitHesapla(vakitler, DateTime(2026, 11, 10, 13, 0));

    expect(sonraki, isNotNull);
    expect(sonraki!.anahtar, 'v_ikindi');
    expect(sonraki.zaman, DateTime(2026, 11, 10, 15, 26));
  });

  test('Yatsıdan sonra ertesi günün imsak vakti döner', () {
    final sonraki =
        sonrakiVakitHesapla(vakitler, DateTime(2026, 11, 10, 20, 0));

    expect(sonraki!.anahtar, 'v_imsak');
    expect(sonraki.zaman, DateTime(2026, 11, 11, 6, 0));
  });

  test('Tam vakit saatinde o vakit geçmiş sayılır', () {
    final sonraki =
        sonrakiVakitHesapla(vakitler, DateTime(2026, 11, 10, 12, 44));

    expect(sonraki!.anahtar, 'v_ikindi');
  });

  test('Geçersiz vakit metinleri atlanır', () {
    final sonraki = sonrakiVakitHesapla(
      {'Fajr': 'gecersiz', 'Dhuhr': '12:44', 'Asr': '15:26'},
      DateTime(2026, 11, 10, 13, 0),
    );

    expect(sonraki!.anahtar, 'v_ikindi');
  });

  test('Hiçbir vakit okunamazsa null döner', () {
    expect(sonrakiVakitHesapla({}, DateTime(2026, 11, 10, 13, 0)), isNull);
  });

  test('Saat dilimi yoksa cihaz duvar saati kullanılır', () {
    final simdi = DateTime(2026, 11, 10, 13, 7, 9);
    expect(sehirDuvarSaati({}, simdi: simdi), simdi);
  });

  test('Şehir saat dilimi verilirse o bölgenin saati döner', () {
    final simdi = DateTime.utc(2026, 11, 10, 10, 0);
    final duvar = sehirDuvarSaati(
      {'_timezone': 'Europe/Istanbul'},
      simdi: simdi,
    );

    expect(duvar.hour, 13);
    expect(duvar.day, 10);
  });
}
