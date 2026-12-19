import 'kamu_spotu_ar.dart';
import 'kamu_spotu_az.dart';
import 'kamu_spotu_bs.dart';
import 'kamu_spotu_de.dart';
import 'kamu_spotu_en.dart';
import 'kamu_spotu_es.dart';
import 'kamu_spotu_fa.dart';
import 'kamu_spotu_fr.dart';
import 'kamu_spotu_id.dart';
import 'kamu_spotu_it.dart';
import 'kamu_spotu_kk.dart';
import 'kamu_spotu_model.dart';
import 'kamu_spotu_ms.dart';
import 'kamu_spotu_nl.dart';
import 'kamu_spotu_ru.dart';
import 'kamu_spotu_sq.dart';
import 'kamu_spotu_tr_bagimlilik.dart';
import 'kamu_spotu_tr_toplum.dart';
import 'kamu_spotu_ur.dart';
import 'kamu_spotu_uz.dart';

class KamuSpotuService {
  KamuSpotuService._();

  static const Map<String, Map<String, KamuSpotuIcerik>> _ekDilKaynaklari = {
    'ar': kamuSpotuIcerikAr,
    'de': kamuSpotuIcerikDe,
    'fr': kamuSpotuIcerikFr,
    'ru': kamuSpotuIcerikRu,
    'az': kamuSpotuIcerikAz,
    'uz': kamuSpotuIcerikUz,
    'kk': kamuSpotuIcerikKk,
    'fa': kamuSpotuIcerikFa,
    'ur': kamuSpotuIcerikUr,
    'id': kamuSpotuIcerikId,
    'ms': kamuSpotuIcerikMs,
    'es': kamuSpotuIcerikEs,
    'it': kamuSpotuIcerikIt,
    'nl': kamuSpotuIcerikNl,
    'bs': kamuSpotuIcerikBs,
    'sq': kamuSpotuIcerikSq,
  };

  static List<KamuSpotu>? _onbellek;
  static Map<String, KamuSpotu>? _idHaritasi;
  static Map<String, List<({KamuSpotu spot, String birlesikNorm})>>?
      _aramaIndeksi;

  static void debugReset() {
    _onbellek = null;
    _idHaritasi = null;
    _aramaIndeksi = null;
  }

  static List<KamuSpotu> get tumu {
    final onbellek = _onbellek;
    if (onbellek != null) return onbellek;

    final trHepsi = <String, KamuSpotuIcerik>{
      ...kamuSpotuIcerikTrBagimlilik,
      ...kamuSpotuIcerikTrToplum,
    };
    final sonuc = <KamuSpotu>[];
    for (final meta in kamuSpotuMetaListesi) {
      final tr = trHepsi[meta.id];
      final en = kamuSpotuIcerikEn[meta.id];
      if (tr != null || en != null) {
        final ekDiller = <String, KamuSpotuIcerik>{};
        for (final giris in _ekDilKaynaklari.entries) {
          final icerik = giris.value[meta.id];
          if (icerik != null) {
            ekDiller[giris.key] = icerik;
          }
        }
        sonuc.add(
          KamuSpotu(
            meta: meta,
            tr: tr ?? en!,
            en: en ?? tr!,
            ekDiller: Map<String, KamuSpotuIcerik>.unmodifiable(ekDiller),
          ),
        );
      }
    }
    _onbellek = List<KamuSpotu>.unmodifiable(sonuc);
    return _onbellek!;
  }

  static KamuSpotu? idIleBul(String id) {
    final harita = _idHaritasi ??= {
      for (final spot in tumu) spot.id: spot,
    };
    return harita[id];
  }

  static KamuSpotu? gununSpotu({DateTime? tarih}) {
    final liste = tumu;
    if (liste.isEmpty) return null;
    final t = tarih ?? DateTime.now();
    final gunFarki = DateTime.utc(
      t.year,
      t.month,
      t.day,
    ).difference(DateTime.utc(2020, 1, 1)).inDays;
    final index = ((gunFarki % liste.length) + liste.length) % liste.length;
    return liste[index];
  }

  static KamuSpotu? sonrakiSpot(String mevcutId) {
    final liste = tumu;
    if (liste.isEmpty) return null;
    final indeks = liste.indexWhere((spot) => spot.id == mevcutId);
    if (indeks == -1) return liste.first;
    return liste[(indeks + 1) % liste.length];
  }

  static String _normalle(String metin) {
    final buffer = StringBuffer();
    for (final rune in metin.runes) {
      if ((rune >= 0x064B && rune <= 0x065F) ||
          rune == 0x0670 ||
          rune == 0x0640) {
        continue;
      }
      switch (rune) {
        case 0x0130:
        case 0x0049:
        case 0x0131:
        case 0x00CE:
        case 0x00EE:
        case 0x0069:
          buffer.write('i');
        case 0x015E:
        case 0x015F:
          buffer.write('s');
        case 0x011E:
        case 0x011F:
          buffer.write('g');
        case 0x00DC:
        case 0x00FC:
        case 0x00DB:
        case 0x00FB:
          buffer.write('u');
        case 0x00D6:
        case 0x00F6:
          buffer.write('o');
        case 0x00C7:
        case 0x00E7:
          buffer.write('c');
        case 0x00C2:
        case 0x00E2:
          buffer.write('a');
        case 0x0622:
        case 0x0623:
        case 0x0625:
        case 0x0671:
          buffer.write('ا');
        case 0x0629:
          buffer.write('ه');
        case 0x0649:
        case 0x06CC:
          buffer.write('ي');
        case 0x06A9:
          buffer.write('ك');
        case 0x0307:
          break;
        default:
          buffer.write(String.fromCharCode(rune).toLowerCase());
      }
    }
    return buffer.toString();
  }

  static String _icerikMetni(KamuSpotuIcerik icerik) {
    return '${icerik.baslik}\n${icerik.slogan}\n${icerik.neden}\n'
        '${icerik.delilMetni}\n${icerik.delilKaynagi}\n'
        '${icerik.adimlar.join('\n')}';
  }

  static List<({KamuSpotu spot, String birlesikNorm})> _aramaIndeksiniGetir(
    String dil,
  ) {
    final onbellek = _aramaIndeksi ??= {};
    final mevcut = onbellek[dil];
    if (mevcut != null) return mevcut;
    final yeni = tumu
        .map(
          (spot) {
            final aktif = spot.icerik(dil);
            final parcalar = <String>[_icerikMetni(aktif)];
            if (!identical(aktif, spot.tr)) {
              parcalar.add(_icerikMetni(spot.tr));
            }
            if (!identical(aktif, spot.en)) {
              parcalar.add(_icerikMetni(spot.en));
            }
            final metin = parcalar.join('\n');
            return (
              spot: spot,
              birlesikNorm: _normalle(metin),
            );
          },
        )
        .toList(growable: false);
    onbellek[dil] = yeni;
    return yeni;
  }

  static List<KamuSpotu> ara(
    String sorgu, {
    KamuSpotuKategori? kategori,
    String dil = 'tr',
  }) {
    final temiz = _normalle(sorgu).trim();
    if (temiz.isEmpty) {
      if (kategori == null) return tumu;
      return tumu
          .where((spot) => spot.kategori == kategori)
          .toList(growable: false);
    }
    final indeks = _aramaIndeksiniGetir(dil);
    final sonuc = <KamuSpotu>[];
    for (final kayit in indeks) {
      if (kategori != null && kayit.spot.kategori != kategori) continue;
      if (kayit.birlesikNorm.contains(temiz)) {
        sonuc.add(kayit.spot);
      }
    }
    return sonuc;
  }
}
