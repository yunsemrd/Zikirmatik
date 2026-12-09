import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik/saat_format.dart';

void main() {
  group('saat_format kenar durumları', () {
    test('hamVakitSaati boş veya yalnızca boşluk birincil değerde yedeğe düşer', () {
      expect(
        hamVakitSaati({'Fajr': '', 'imsak': '05:12 (+03)'}, 'Fajr', 'imsak'),
        '05:12',
      );
      expect(
        hamVakitSaati({'Fajr': '   ', 'imsak': ' 05:15 '}, 'Fajr', 'imsak'),
        '05:15',
      );
      expect(
        hamVakitSaati({'Fajr': '', 'imsak': ''}, 'Fajr', 'imsak'),
        '--:--',
      );
      expect(
        hamVakitSaati({}, 'Fajr', 'imsak'),
        '--:--',
      );
      expect(
        hamVakitSaati({'Fajr': '04:58 (+03)', 'imsak': '05:00'}, 'Fajr', 'imsak'),
        '04:58',
      );
    });

    test('dakikaDegeri aralık kontrolü ve parantez/saniye ayrıştırmasını doğrular', () {
      expect(dakikaDegeri('05:30'), 330);
      expect(dakikaDegeri('05:30 (+03)'), 330);
      expect(dakikaDegeri('05:30(+03)'), 330);
      expect(dakikaDegeri('05:30:45'), 330);
      expect(dakikaDegeri('00:00'), 0);
      expect(dakikaDegeri('23:59'), 1439);

      expect(dakikaDegeri('24:00'), isNull);
      expect(dakikaDegeri('12:60'), isNull);
      expect(dakikaDegeri('-1:00'), isNull);
      expect(dakikaDegeri('05:30abc'), isNull);
      expect(dakikaDegeri(''), isNull);
      expect(dakikaDegeri(null), isNull);
    });

    test('dakikaGoster negatif ve gün aşan dakikaları 24 saate sarar', () {
      expect(dakikaGoster(-30), '23:30');
      expect(dakikaGoster(-1470), '23:30');
      expect(dakikaGoster(0), '00:00');
      expect(dakikaGoster(1440), '00:00');
    });
  });
}
