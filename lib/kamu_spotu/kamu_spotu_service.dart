import '../metin_normalizasyon.dart';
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

  static String _normalle(String metin) =>
      aramaMetniNormalize(metin, urduHehEsle: false);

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
