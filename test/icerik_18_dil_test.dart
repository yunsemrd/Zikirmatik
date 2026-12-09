import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik/esmaul_husna_ceviriler.dart';
import 'package:zikirmatik/esmaul_husna_page.dart';
import 'package:zikirmatik/kamu_spotu/kamu_spotu_service.dart';
import 'package:zikirmatik/languages.dart';
import 'package:zikirmatik/tesbihat_ceviriler.dart';
import 'package:zikirmatik/tesbihat_page.dart';

void main() {
  final tumDiller = dunyaDilleriMap.keys.toList();
  final ekDiller = tumDiller.where((d) => d != 'tr' && d != 'en').toList();

  test('dunyaDilleriMap 18 dil ve 16 ek dil icerir', () {
    expect(tumDiller.length, 18);
    expect(ekDiller.length, 16);
  });

  test('Esmaul Husna 99 isim 18 dilde eksiksiz anlam icerir', () {
    expect(esmaulHusnaListesi.length, 99);

    for (final dil in tumDiller) {
      for (final esma in esmaulHusnaListesi) {
        expect(
          esma.anlam(dil).trim(),
          isNotEmpty,
          reason: 'Esma #${esma.sira} ($dil) bos anlam',
        );
      }
    }

    final ilkEsma = esmaulHusnaListesi.firstWhere((e) => e.sira == 1);
    final ilkEn = ilkEsma.anlam('en').trim();

    for (final dil in ekDiller) {
      final liste = esmaAnlamlari[dil];
      expect(liste, isNotNull, reason: 'esmaAnlamlari[$dil] eksik');
      expect(liste!.length, 99, reason: 'esmaAnlamlari[$dil] 99 oge degil');
      for (var i = 0; i < liste.length; i++) {
        expect(
          liste[i].trim(),
          isNotEmpty,
          reason: 'esmaAnlamlari[$dil][$i] bos',
        );
      }
      expect(
        ilkEsma.anlam(dil).trim(),
        isNot(equals(ilkEn)),
        reason: 'Esma #1 ($dil) Ingilizce ile ayni olmamali',
      );
    }
  });

  test('Tesbihat 7 adim 18 dilde eksiksiz baslik ve meal icerir', () {
    expect(tesbihatAdimlari.length, 7);

    for (final dil in tumDiller) {
      for (final adim in tesbihatAdimlari) {
        expect(
          adim.baslikDil(dil).trim(),
          isNotEmpty,
          reason: 'Tesbihat #${adim.sira} ($dil) bos baslik',
        );
        expect(
          adim.mealiDil(dil).trim(),
          isNotEmpty,
          reason: 'Tesbihat #${adim.sira} ($dil) bos meal',
        );
      }
    }

    for (final dil in ekDiller) {
      final liste = tesbihatCevirileri[dil];
      expect(liste, isNotNull, reason: 'tesbihatCevirileri[$dil] eksik');
      expect(
        liste!.length,
        7,
        reason: 'tesbihatCevirileri[$dil] 7 oge degil',
      );
      for (var i = 0; i < liste.length; i++) {
        expect(
          liste[i].baslik.trim(),
          isNotEmpty,
          reason: 'tesbihatCevirileri[$dil][$i].baslik bos',
        );
        expect(
          liste[i].meali.trim(),
          isNotEmpty,
          reason: 'tesbihatCevirileri[$dil][$i].meali bos',
        );
      }
    }
  });

  test('Kamu Spotu 18 icerik 18 dilde eksiksiz metin ve adim icerir', () {
    final spotlar = KamuSpotuService.tumu;
    expect(spotlar.length, 18);

    for (final spot in spotlar) {
      for (final ekDil in ekDiller) {
        expect(
          spot.ekDiller.containsKey(ekDil),
          isTrue,
          reason: 'KamuSpotu ${spot.id} ekDiller icinde $ekDil eksik',
        );
      }

      for (final dil in tumDiller) {
        expect(
          spot.baslik(dil).trim(),
          isNotEmpty,
          reason: '${spot.id} ($dil) baslik bos',
        );
        expect(
          spot.slogan(dil).trim(),
          isNotEmpty,
          reason: '${spot.id} ($dil) slogan bos',
        );
        expect(
          spot.neden(dil).trim(),
          isNotEmpty,
          reason: '${spot.id} ($dil) neden bos',
        );
        expect(
          spot.delilTuru(dil).trim(),
          isNotEmpty,
          reason: '${spot.id} ($dil) delilTuru bos',
        );
        expect(
          spot.delilMetni(dil).trim(),
          isNotEmpty,
          reason: '${spot.id} ($dil) delilMetni bos',
        );
        expect(
          spot.delilKaynagi(dil).trim(),
          isNotEmpty,
          reason: '${spot.id} ($dil) delilKaynagi bos',
        );
        final adimListesi = spot.adimlar(dil);
        expect(
          adimListesi,
          isNotEmpty,
          reason: '${spot.id} ($dil) adimlar bos liste',
        );
        for (var i = 0; i < adimListesi.length; i++) {
          expect(
            adimListesi[i].trim(),
            isNotEmpty,
            reason: '${spot.id} ($dil) adimlar[$i] bos',
          );
        }
      }
    }
  });
}
