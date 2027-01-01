import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'gorsel_kart_paylas.dart';
import 'kamu_spotu/kamu_spotu_en.dart';
import 'kamu_spotu/kamu_spotu_gorsel.dart';
import 'kamu_spotu/kamu_spotu_model.dart';
import 'kamu_spotu/kamu_spotu_service.dart';
import 'kamu_spotu/kamu_spotu_takip_servisi.dart';
import 'languages.dart';
import 'theme/app_theme.dart';
import 'widgets/common/app_background.dart';
import 'widgets/common/app_card.dart';
import 'widgets/common/app_sheet.dart';

class KamuSpotuPage extends StatefulWidget {
  final String? baslangicSpotId;

  const KamuSpotuPage({super.key, this.baslangicSpotId});

  @override
  State<KamuSpotuPage> createState() => _KamuSpotuPageState();
}

class _KamuSpotuPageState extends State<KamuSpotuPage> {
  static const Duration _aramaGecikmesi = Duration(milliseconds: 80);

  late final TextEditingController _aramaController;
  Timer? _aramaDebounce;
  String _sorgu = '';
  KamuSpotuKategori? _seciliKategori;
  bool _sadeceKaydedilenler = false;
  String? _gununSpotuId;

  @override
  void initState() {
    super.initState();
    _aramaController = TextEditingController();
    _gununSpotuId = widget.baslangicSpotId;
    if (!KamuSpotuTakipServisi.hazir) {
      KamuSpotuTakipServisi.init().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _aramaDebounce?.cancel();
    _aramaController.dispose();
    super.dispose();
  }

  KamuSpotu? _aktifGununSpotu(List<KamuSpotu> tumSpotlar) {
    if (tumSpotlar.isEmpty) return null;
    if (_gununSpotuId != null) {
      final secili = KamuSpotuService.idIleBul(_gununSpotuId!);
      if (secili != null) return secili;
    }
    return KamuSpotuService.gununSpotu() ?? tumSpotlar.first;
  }

  void _sonrakiSpotSec(List<KamuSpotu> tumSpotlar, KamuSpotu mevcut) {
    if (tumSpotlar.isEmpty) return;
    final indeks = tumSpotlar.indexWhere((s) => s.id == mevcut.id);
    final sonrakiIndeks = indeks == -1 ? 0 : (indeks + 1) % tumSpotlar.length;
    setState(() {
      _gununSpotuId = tumSpotlar[sonrakiIndeks].id;
    });
  }

  void _filtreleriTemizle() {
    _aramaDebounce?.cancel();
    _aramaController.clear();
    setState(() {
      _sorgu = '';
      _seciliKategori = null;
      _sadeceKaydedilenler = false;
    });
  }

  void _aramaDegisti(String deger) {
    _aramaDebounce?.cancel();
    if (deger.trim().isEmpty) {
      if (_sorgu != deger) {
        setState(() => _sorgu = deger);
      }
      return;
    }
    _aramaDebounce = Timer(_aramaGecikmesi, () {
      if (!mounted) return;
      setState(() => _sorgu = deger);
    });
  }

  Future<void> _paylasAc(
    BuildContext ctx,
    KamuSpotu spot,
    String dil,
  ) {
    return GorselKartPaylas.goster(
      context: ctx,
      kategori: kamuSpotuUiMetni('baslik', dil),
      baslik: spot.baslik(dil),
      metin: '${spot.slogan(dil)}\n\n${spot.delilMetni(dil)}',
      kaynak: spot.delilKaynagi(dil),
    );
  }

  Future<void> _detayAc(KamuSpotu spot, String dil) {
    return showAppSheet<void>(
      context: context,
      title: spot.baslik(dil),
      subtitle: kamuSpotuKategoriEtiketi(spot.kategori, dil),
      heightFactor: 0.88,
      builder: (sheetContext) => _KamuSpotuDetaySheetIcerigi(
        spot: spot,
        dil: dil,
        onPaylas: () => _paylasAc(sheetContext, spot, dil),
      ),
    );
  }

  Widget _iradeOzetiKarti(
    List<BirakmaTakibi> takipler,
    String dil,
  ) {
    final simdi = DateTime.now();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            kamuSpotuUiMetni('irade_sayaci', dil),
            textDirection: metinYonu,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < takipler.length; i++) ...[
            if (i > 0) const Divider(height: 16, color: AppColors.border),
            _iradeOzetSatiri(takipler[i], simdi, dil),
          ],
        ],
      ),
    );
  }

  Widget _iradeOzetSatiri(
    BirakmaTakibi takip,
    DateTime simdi,
    String dil,
  ) {
    final spot = KamuSpotuService.idIleBul(takip.spotId);
    final gun = takip.gecenGun(simdi);
    final saat = takip.gecenSaat(simdi) % 24;
    final sonrakiTas = takip.sonrakiKilometreTasi(simdi);
    final ulasilanTas = takip.ulasilanKilometreTasi(simdi);

    return InkWell(
      onTap: spot == null ? null : () => _detayAc(spot, dil),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  spot?.baslik(dil) ?? takip.spotId,
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '$gun ${kamuSpotuUiMetni('temiz_gun', dil)}, $saat ${kamuSpotuUiMetni('temiz_saat', dil)}',
                  textDirection: metinYonu,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.gold,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            if (takip.gunlukMaliyet > 0 ||
                ulasilanTas != null ||
                sonrakiTas != null) ...[
              const SizedBox(height: 4),
              Wrap(
                spacing: 12,
                runSpacing: 2,
                children: [
                  if (takip.gunlukMaliyet > 0)
                    Text(
                      '${kamuSpotuUiMetni('biriken_tasarruf', dil)}: ${_tasarrufMetni(takip.birikenTasarruf(simdi))}',
                      textDirection: metinYonu,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  if (ulasilanTas != null)
                    Text(
                      '${kamuSpotuUiMetni('kilometre_tasi', dil)}: ${_gunKisaltmasi(ulasilanTas, dil)}',
                      textDirection: metinYonu,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    )
                  else if (sonrakiTas != null)
                    Text(
                      '${kamuSpotuUiMetni('sonraki_hedef', dil)}: ${_gunKisaltmasi(sonrakiTas, dil)}',
                      textDirection: metinYonu,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _aramaKutusu(String dil) {
    final kenarlik = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      child: TextField(
        key: const Key('kamu_spotu_arama_input'),
        controller: _aramaController,
        textDirection: metinYonu,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        onChanged: _aramaDegisti,
        onSubmitted: (deger) {
          _aramaDebounce?.cancel();
          setState(() => _sorgu = deger);
        },
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          border: kenarlik,
          enabledBorder: kenarlik,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            borderSide: const BorderSide(color: AppColors.borderStrong),
          ),
          hintText: kamuSpotuUiMetni('arama_ipucu', dil),
          hintStyle: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 19,
            color: AppColors.textMuted,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 44,
            minHeight: 48,
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 48,
            minHeight: 48,
          ),
          suffixIcon: _sorgu.isEmpty
              ? null
              : IconButton(
                  key: const Key('kamu_spotu_arama_temizle_buton'),
                  tooltip: ceviri('temizle'),
                  onPressed: () {
                    _aramaDebounce?.cancel();
                    _aramaController.clear();
                    setState(() => _sorgu = '');
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _kategoriSeridi(String dil) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            _kategoriCipi(
              chipKey: const Key('kamu_spotu_kat_tumu'),
              etiket: kamuSpotuKategoriEtiketi(null, dil),
              secili: _seciliKategori == null && !_sadeceKaydedilenler,
              onSelected: () => setState(() {
                _seciliKategori = null;
                _sadeceKaydedilenler = false;
              }),
            ),
            const SizedBox(width: 6),
            _kategoriCipi(
              chipKey: const Key('kamu_spotu_kat_kaydedilenler'),
              etiket: kamuSpotuUiMetni('kaydedilenler', dil),
              secili: _sadeceKaydedilenler,
              onSelected: () => setState(() {
                _sadeceKaydedilenler = true;
                _seciliKategori = null;
              }),
            ),
            for (final kat in KamuSpotuKategori.values) ...[
              const SizedBox(width: 6),
              _kategoriCipi(
                chipKey: Key('kamu_spotu_kat_${kat.name}'),
                etiket: kamuSpotuKategoriEtiketi(kat, dil),
                secili: !_sadeceKaydedilenler && _seciliKategori == kat,
                onSelected: () => setState(() {
                  _seciliKategori = kat;
                  _sadeceKaydedilenler = false;
                }),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _kategoriCipi({
    required Key chipKey,
    required String etiket,
    required bool secili,
    required VoidCallback onSelected,
  }) {
    return Semantics(
      button: true,
      selected: secili,
      child: InkWell(
        key: chipKey,
        onTap: onSelected,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: secili ? AppColors.gold : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            child: Text(
              etiket,
              textDirection: metinYonu,
              style: TextStyle(
                fontSize: 13,
                fontWeight: secili ? FontWeight.w600 : FontWeight.w500,
                color: secili ? AppColors.gold : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tumKonularBasligi(String dil) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 6),
      child: Text(
        kamuSpotuUiMetni('tum_konular', dil),
        textDirection: metinYonu,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _sonucYokKarti(String dil) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AppCard(
        key: const Key('kamu_spotu_sonuc_yok'),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 32,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 10),
            Text(
              kamuSpotuUiMetni('sonuc_yok', dil),
              textAlign: TextAlign.center,
              textDirection: metinYonu,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (_sorgu.trim().isNotEmpty ||
                _seciliKategori != null ||
                _sadeceKaydedilenler) ...[
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: _filtreleriTemizle,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text(
                  kamuSpotuKategoriEtiketi(null, dil),
                  textDirection: metinYonu,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageManager.activeLanguage,
      builder: (context, dil, _) {
        return ValueListenableBuilder<int>(
          valueListenable: KamuSpotuTakipServisi.degisimNotifier,
          builder: (context, _, _) {
            final tumSpotlar = KamuSpotuService.tumu;
            final filtreBos = _sorgu.trim().isEmpty &&
                _seciliKategori == null &&
                !_sadeceKaydedilenler;
            final gununSpotu = filtreBos ? _aktifGununSpotu(tumSpotlar) : null;
            final aktifTakipler = KamuSpotuTakipServisi.aktifTakipler();
            final iradeOzetiGoster = filtreBos && aktifTakipler.isNotEmpty;

            var eslesenler = KamuSpotuService.ara(
              _sorgu,
              kategori: _seciliKategori,
              dil: dil,
            );
            if (_sadeceKaydedilenler) {
              final kayitlar = KamuSpotuTakipServisi.kaydedilenler();
              eslesenler = eslesenler
                  .where((s) => kayitlar.contains(s.id))
                  .toList();
            }

            final gununSpotuGoster = gununSpotu != null;
            final tumKonularBaslikGoster =
                filtreBos && gununSpotuGoster && eslesenler.isNotEmpty;
            final sonucYok = eslesenler.isEmpty;

            final iradeSayisi = iradeOzetiGoster ? 1 : 0;
            final gununSayisi = gununSpotuGoster ? 1 : 0;
            final baslikSayisi = tumKonularBaslikGoster ? 1 : 0;
            final bosSayisi = sonucYok ? 1 : 0;
            final toplamOge = iradeSayisi +
                gununSayisi +
                baslikSayisi +
                bosSayisi +
                eslesenler.length;

            final simdi = DateTime.now();

            return Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                foregroundColor: AppColors.textPrimary,
                titleSpacing: 0,
                title: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    kamuSpotuUiMetni('baslik', dil),
                    textDirection: metinYonu,
                    maxLines: 1,
                  ),
                ),
              ),
              body: AppBackground(
                showKaaba: false,
                child: SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      _aramaKutusu(dil),
                      _kategoriSeridi(dil),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          cacheExtent: 480,
                          itemCount: toplamOge,
                          itemBuilder: (context, index) {
                            if (iradeOzetiGoster && index == 0) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: _iradeOzetiKarti(aktifTakipler, dil),
                              );
                            }
                            if (gununSpotuGoster && index == iradeSayisi) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: RepaintBoundary(
                                  child: KamuSpotuGununSpotuKarti(
                                    spot: gununSpotu,
                                    dil: dil,
                                    kayitliMi: KamuSpotuTakipServisi.kayitliMi(
                                      gununSpotu.id,
                                    ),
                                    onKaydet: () =>
                                        KamuSpotuTakipServisi.kayitDegistir(
                                      gununSpotu.id,
                                    ),
                                    onDetay: () => _detayAc(gununSpotu, dil),
                                    onSonraki: () => _sonrakiSpotSec(
                                      tumSpotlar,
                                      gununSpotu,
                                    ),
                                    onPaylas: () =>
                                        _paylasAc(context, gununSpotu, dil),
                                  ),
                                ),
                              );
                            }
                            if (tumKonularBaslikGoster &&
                                index == iradeSayisi + gununSayisi) {
                              return _tumKonularBasligi(dil);
                            }
                            if (sonucYok &&
                                index ==
                                    iradeSayisi + gununSayisi + baslikSayisi) {
                              return _sonucYokKarti(dil);
                            }
                            final spotIndeks = index -
                                iradeSayisi -
                                gununSayisi -
                                baslikSayisi -
                                bosSayisi;
                            final spot = eslesenler[spotIndeks];
                            final takip =
                                KamuSpotuTakipServisi.takipBul(spot.id);
                            final tamamlanan =
                                KamuSpotuTakipServisi.tamamlananAdimlar(
                              spot.id,
                            ).length;
                            final toplamAdim = spot.adimlar(dil).length;

                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (spotIndeks > 0)
                                  const Divider(
                                    height: 1,
                                    color: AppColors.border,
                                  ),
                                RepaintBoundary(
                                  child: KamuSpotuListeKarti(
                                    key: Key('kamu_spotu_karti_${spot.id}'),
                                    spot: spot,
                                    dil: dil,
                                    kayitliMi: KamuSpotuTakipServisi.kayitliMi(
                                      spot.id,
                                    ),
                                    onKaydet: () =>
                                        KamuSpotuTakipServisi.kayitDegistir(
                                      spot.id,
                                    ),
                                    tamamlananAdim: tamamlanan,
                                    toplamAdim: toplamAdim,
                                    temizGun: takip?.gecenGun(simdi),
                                    onTap: () => _detayAc(spot, dil),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

String? _sayiMetniniNormalle(String ham) {
  final buffer = StringBuffer();
  var arapcaOndalikSayisi = 0;
  for (final rune in ham.trim().runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x0030 + (rune - 0x0660));
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x0030 + (rune - 0x06F0));
    } else if (rune == 0x066B) {
      arapcaOndalikSayisi++;
      buffer.write('\u066B');
    } else if (rune == 0x066C || rune == 0x0020 || rune == 0x00A0) {
      continue;
    } else if ((rune >= 0x0030 && rune <= 0x0039) ||
        rune == 0x002E ||
        rune == 0x002C) {
      buffer.writeCharCode(rune);
    } else {
      return null;
    }
  }
  final s = buffer.toString();
  if (s.isEmpty) return null;
  if (arapcaOndalikSayisi > 1) return null;
  if (arapcaOndalikSayisi == 1) {
    final parcalar = s.split('\u066B');
    final solHam = parcalar[0];
    final sag = parcalar[1];
    if (sag.isEmpty || !RegExp(r'^\d+$').hasMatch(sag)) {
      return null;
    }
    if (solHam.isEmpty) {
      return '0.$sag';
    }
    if (solHam.contains('.') || solHam.contains(',')) {
      if (!RegExp(r'^\d{1,3}([.,]\d{3})+$').hasMatch(solHam)) {
        return null;
      }
      final sol = solHam.replaceAll('.', '').replaceAll(',', '');
      return '$sol.$sag';
    }
    if (!RegExp(r'^\d+$').hasMatch(solHam)) {
      return null;
    }
    return '$solHam.$sag';
  }
  final sonNokta = s.lastIndexOf('.');
  final sonVirgul = s.lastIndexOf(',');
  if (sonNokta >= 0 && sonVirgul >= 0) {
    final sonIndex = sonNokta > sonVirgul ? sonNokta : sonVirgul;
    final ondalikAyrac = s[sonIndex];
    final binlikAyrac = ondalikAyrac == '.' ? ',' : '.';
    final tam = s.substring(0, sonIndex);
    final kesir = s.substring(sonIndex + 1);
    if (kesir.isEmpty ||
        kesir.contains('.') ||
        kesir.contains(',') ||
        !RegExp(r'^\d+$').hasMatch(kesir)) {
      return null;
    }
    final binlikDesen = RegExp(
      r'^\d{1,3}(' + RegExp.escape(binlikAyrac) + r'\d{3})+$',
    );
    if (!binlikDesen.hasMatch(tam)) {
      return null;
    }
    return '${tam.replaceAll(binlikAyrac, '')}.$kesir';
  }
  final ayrac = sonNokta >= 0 ? '.' : (sonVirgul >= 0 ? ',' : null);
  if (ayrac == null) {
    return RegExp(r'^\d+$').hasMatch(s) ? s : null;
  }
  final parcalar = s.split(ayrac);
  if (parcalar.length > 2) {
    final ilk = parcalar.first;
    final binlikGecerli = RegExp(r'^[1-9]\d{0,2}$').hasMatch(ilk) &&
        parcalar.skip(1).every((p) => RegExp(r'^\d{3}$').hasMatch(p));
    if (!binlikGecerli) {
      return null;
    }
    return parcalar.join();
  }
  final sol = parcalar[0];
  final sag = parcalar[1];
  if (sag.isEmpty || !RegExp(r'^\d+$').hasMatch(sag)) {
    return null;
  }
  if (sol.isEmpty) {
    return '0.$sag';
  }
  if (!RegExp(r'^\d+$').hasMatch(sol)) {
    return null;
  }
  if (sag.length == 3 && sol.length <= 3 && sol != '0') {
    return '$sol$sag';
  }
  return '$sol.$sag';
}

String _tasarrufMetni(double tutar) {
  if (tutar >= 100) {
    return tutar.toStringAsFixed(0);
  }
  return tutar.toStringAsFixed(2);
}

String _gunKisaltmasi(int gun, String dil) {
  final ek = switch (dil) {
    'tr' || 'az' => 'G',
    'ar' => 'ي',
    'de' => 'T',
    'fr' => 'J',
    'ru' => 'д',
    'uz' => 'K',
    'kk' => 'к',
    'fa' => 'ر',
    'ur' => 'دن',
    'id' || 'ms' => 'H',
    'it' => 'g',
    'nl' || 'bs' || 'sq' || 'es' => 'd',
    _ => 'd',
  };
  return '$gun$ek';
}

class _KamuSpotuDetaySheetIcerigi extends StatefulWidget {
  final KamuSpotu spot;
  final String dil;
  final VoidCallback onPaylas;

  const _KamuSpotuDetaySheetIcerigi({
    required this.spot,
    required this.dil,
    required this.onPaylas,
  });

  @override
  State<_KamuSpotuDetaySheetIcerigi> createState() =>
      _KamuSpotuDetaySheetIcerigiState();
}

class _KamuSpotuDetaySheetIcerigiState
    extends State<_KamuSpotuDetaySheetIcerigi> {
  late final TextEditingController _maliyetController;

  @override
  void initState() {
    super.initState();
    _maliyetController = TextEditingController();
  }

  @override
  void dispose() {
    _maliyetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spot = widget.spot;
    final dil = widget.dil;
    final adimlar = spot.adimlar(dil);
    final destek = spot.destekHatti(dil).trim();

    return ValueListenableBuilder<int>(
      valueListenable: KamuSpotuTakipServisi.degisimNotifier,
      builder: (context, _, _) {
        final kayitli = KamuSpotuTakipServisi.kayitliMi(spot.id);
        final tamamlananlar = KamuSpotuTakipServisi.tamamlananAdimlar(spot.id);

        return Directionality(
          textDirection: metinYonu,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KamuSpotuDetayBaslik(spot: spot, dil: dil),
                      const SizedBox(height: 10),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton.icon(
                          key: Key('kamu_spotu_detay_kaydet_${spot.id}'),
                          onPressed: () =>
                              KamuSpotuTakipServisi.kayitDegistir(spot.id),
                          style: TextButton.styleFrom(
                            foregroundColor: kayitli
                                ? AppColors.gold
                                : AppColors.textSecondary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            minimumSize: const Size(48, 48),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: Icon(
                            kayitli
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 17,
                          ),
                          label: Text(
                            kamuSpotuUiMetni(
                              kayitli ? 'kaydedildi' : 'kaydet',
                              dil,
                            ),
                            textDirection: metinYonu,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      if (spot.birakilabilirMi) ...[
                        const SizedBox(height: 10),
                        _birakmaTakibiBlogu(spot: spot, dil: dil),
                      ],
                      const SizedBox(height: 18),
                      _delilKutusu(spot, dil),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Divider(height: 1, color: AppColors.border),
                      ),
                      _bolumBasligi(
                        baslik: kamuSpotuUiMetni('neden_baslik', dil),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        spot.neden(dil),
                        textDirection: metinYonu,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.68,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Divider(height: 1, color: AppColors.border),
                      ),
                      _bolumBasligi(
                        baslik: kamuSpotuUiMetni('adimlar_baslik', dil),
                        sagEtiket: '${tamamlananlar.length}/${adimlar.length}',
                      ),
                      const SizedBox(height: 8),
                      for (var i = 0; i < adimlar.length; i++) ...[
                        if (i > 0)
                          const Divider(
                            height: 1,
                            color: AppColors.border,
                          ),
                        _adimSatiri(
                          spotId: spot.id,
                          indeks: i,
                          adim: adimlar[i],
                          tamamlandi: tamamlananlar.contains(i),
                        ),
                      ],
                      if (destek.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        const Divider(height: 1, color: AppColors.border),
                        const SizedBox(height: 14),
                        _destekSeridi(destek),
                      ],
                    ],
                  ),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                    child: FilledButton.icon(
                      key: Key('kamu_spotu_paylas_buton_${spot.id}'),
                      onPressed: widget.onPaylas,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.background,
                        minimumSize: const Size(double.infinity, 48),
                      ),
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: Text(
                        kamuSpotuUiMetni('paylas_buton', dil),
                        textDirection: metinYonu,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _birakmaTakibiBlogu({
    required KamuSpotu spot,
    required String dil,
  }) {
    final takip = KamuSpotuTakipServisi.takipBul(spot.id);
    final simdi = DateTime.now();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: takip == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  kamuSpotuUiMetni('irade_sayaci', dil),
                  textDirection: metinYonu,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: Key('kamu_spotu_maliyet_input_${spot.id}'),
                  controller: _maliyetController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'[0-9\u0660-\u0669\u06F0-\u06F9.,\u066B\u066C ]'),
                    ),
                    LengthLimitingTextInputFormatter(16),
                  ],
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.surface,
                    hintText: kamuSpotuUiMetni('gunluk_maliyet_ipucu', dil),
                    hintStyle: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      borderSide: BorderSide(color: AppColors.gold, width: 1.2),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  key: Key('kamu_spotu_takip_baslat_${spot.id}'),
                  onPressed: () {
                    final ham = _sayiMetniniNormalle(_maliyetController.text);
                    final parsed = ham == null ? null : double.tryParse(ham);
                    final maliyet =
                        (parsed == null || !parsed.isFinite || parsed < 0)
                            ? 0.0
                            : parsed;
                    KamuSpotuTakipServisi.takipBaslat(
                      spot.id,
                      gunlukMaliyet: maliyet,
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.background,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                  child: Text(
                    kamuSpotuUiMetni('takip_baslat', dil),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      kamuSpotuUiMetni('irade_sayaci', dil),
                      textDirection: metinYonu,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '${takip.gecenGun(simdi)} ${kamuSpotuUiMetni('temiz_gun', dil)}, ${takip.gecenSaat(simdi) % 24} ${kamuSpotuUiMetni('temiz_saat', dil)}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.gold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                if (takip.gunlukMaliyet > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${kamuSpotuUiMetni('biriken_tasarruf', dil)}: ${_tasarrufMetni(takip.birikenTasarruf(simdi))}',
                    textDirection: metinYonu,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    for (final tas in BirakmaTakibi.kilometreTaslari)
                      _kilometreTasiEtiketi(
                        gun: tas,
                        dil: dil,
                        ulasildi: takip.gecenGun(simdi) >= tas,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 4),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  children: [
                    TextButton(
                      key: Key('kamu_spotu_takip_sifirla_${spot.id}'),
                      onPressed: () =>
                          KamuSpotuTakipServisi.takipSifirla(spot.id),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        minimumSize: const Size(48, 48),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        kamuSpotuUiMetni('takip_sifirla', dil),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    TextButton(
                      key: Key('kamu_spotu_takip_bitir_${spot.id}'),
                      onPressed: () =>
                          KamuSpotuTakipServisi.takipKaldir(spot.id),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textMuted,
                        minimumSize: const Size(48, 48),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        kamuSpotuUiMetni('takip_bitir', dil),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _kilometreTasiEtiketi({
    required int gun,
    required String dil,
    required bool ulasildi,
  }) {
    return Container(
      padding: const EdgeInsets.only(bottom: 3),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ulasildi ? AppColors.gold : Colors.transparent,
            width: 1.5,
          ),
        ),
      ),
      child: Text(
        _gunKisaltmasi(gun, dil),
        style: TextStyle(
          fontSize: 12,
          fontWeight: ulasildi ? FontWeight.w600 : FontWeight.w500,
          color: ulasildi ? AppColors.textPrimary : AppColors.textMuted,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  Widget _bolumBasligi({
    required String baslik,
    String? sagEtiket,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            baslik,
            textDirection: metinYonu,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (sagEtiket != null)
          Text(
            sagEtiket,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
      ],
    );
  }

  Widget _delilKutusu(KamuSpotu spot, String dil) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 0, 4),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: AppColors.gold, width: 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            spot.delilTuru(dil),
            textDirection: metinYonu,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            spot.delilMetni(dil),
            textDirection: metinYonu,
            style: const TextStyle(
              fontSize: 15,
              height: 1.65,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '— ${spot.delilKaynagi(dil)}',
            textDirection: metinYonu,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _adimSatiri({
    required String spotId,
    required int indeks,
    required String adim,
    required bool tamamlandi,
  }) {
    return InkWell(
      key: Key('kamu_spotu_adim_${spotId}_$indeks'),
      onTap: () => KamuSpotuTakipServisi.adimDegistir(spotId, indeks),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 24),
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: tamamlandi
                    ? Icon(
                        Icons.check_rounded,
                        size: 17,
                        color: AppColors.gold,
                      )
                    : Text(
                        '${indeks + 1}.',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                adim,
                textDirection: metinYonu,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.55,
                  color: tamamlandi
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                  decoration: tamamlandi
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _destekSeridi(String destek) {
    return Text(
      destek,
      textDirection: metinYonu,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.5,
        color: AppColors.textSecondary,
      ),
    );
  }
}
