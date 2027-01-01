import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../cities.dart';
import '../kerahat_service.dart';
import '../languages.dart';
import '../location_service.dart';
import '../notification_service.dart';
import '../prayer_service.dart';
import '../saat_format.dart';
import '../sonraki_vakit.dart';
import '../storage_service.dart';
import '../theme/app_theme.dart';
import 'common/app_sheet.dart';
import 'home/prayer_display.dart';

class _DilGirdisi {
  final String kod;
  final String ad;
  final String adKucuk;

  const _DilGirdisi({
    required this.kod,
    required this.ad,
    required this.adKucuk,
  });
}

class _SehirAramaGirdisi {
  final String sehir;
  final String baslik;
  final String altBaslik;
  final List<String> aramaAnahtarlari;

  const _SehirAramaGirdisi({
    required this.sehir,
    required this.baslik,
    required this.altBaslik,
    required this.aramaAnahtarlari,
  });
}

class _SehirAramaIndeksi {
  final String dil;
  final List<_SehirAramaGirdisi> girdiler;
  final Set<String> tamEslesmeler;

  const _SehirAramaIndeksi({
    required this.dil,
    required this.girdiler,
    required this.tamEslesmeler,
  });
}

class VakitSheetDurumu {
  final String seciliSehir;
  final bool yukleniyor;
  final String hataMesaji;
  final Map<String, dynamic> vakitler;
  final KerahatVakitleri kerahat;

  const VakitSheetDurumu({
    required this.seciliSehir,
    required this.yukleniyor,
    required this.hataMesaji,
    required this.vakitler,
    required this.kerahat,
  });
}

class AppDialogs {
  static const double _dilSatirYuksekligi = 50;
  static const double _tekSatirTileYuksekligi = 52;
  static const double _ciftSatirTileYuksekligi = 64;

  static String _dilAramaKucukHarf(String metin) {
    return metin
        .replaceAll('İ', 'i')
        .replaceAll('ı', 'i')
        .toLowerCase();
  }

  static String _turkceBuyukHarf(String metin) {
    return metin
        .replaceAll('i', 'İ')
        .replaceAll('ı', 'I')
        .toUpperCase();
  }

  static final List<_DilGirdisi> _dilGirdileri = [
    for (final entry in dunyaDilleriMap.entries)
      _DilGirdisi(
        kod: entry.key,
        ad: entry.value,
        adKucuk: _dilAramaKucukHarf(entry.value),
      ),
  ];

  static _SehirAramaIndeksi? _sehirIndeksiOnbellek;

  static _SehirAramaIndeksi _sehirIndeksiGetir() {
    final dil = LanguageManager.current;
    final mevcut = _sehirIndeksiOnbellek;
    if (mevcut != null && mevcut.dil == dil) return mevcut;

    final turkiyeEtiketi = ceviri('turkiye');
    final tamEslesmeler = <String>{};
    final girdiler = <_SehirAramaGirdisi>[];

    for (final k in kitaSirasi) {
      tamEslesmeler.add(aramaAnahtari(ceviri(kitaAnahtari(k))));
    }
    for (final u in dunyaUlkeleri) {
      tamEslesmeler.add(aramaAnahtari(u.ad));
      tamEslesmeler.add(aramaAnahtari(ulkeAdiGoster(u.ad)));
      tamEslesmeler.add(aramaAnahtari(ulkeAdiGoster(u.ad, 'tr')));
      tamEslesmeler.add(aramaAnahtari(ulkeAdiGoster(u.ad, 'en')));
    }

    for (final s in tumSehirler) {
      final baslik = sehirAdiGoster(s);
      final sHam = aramaAnahtari(s);
      final sDil = aramaAnahtari(baslik);
      final sTr = aramaAnahtari(sehirAdiGoster(s, 'tr'));
      final sEn = aramaAnahtari(sehirAdiGoster(s, 'en'));
      tamEslesmeler
        ..add(sHam)
        ..add(sDil)
        ..add(sTr)
        ..add(sEn);

      final aramaSeti = <String>{sHam, sDil, sTr, sEn};
      final ulke = ulkeBul(s);
      final String altBaslik;
      if (ulke != null) {
        altBaslik = ulkeAdiGoster(ulke.ad);
        aramaSeti
          ..add(aramaAnahtari(ulke.ad))
          ..add(aramaAnahtari(altBaslik))
          ..add(aramaAnahtari(ulkeAdiGoster(ulke.ad, 'tr')))
          ..add(aramaAnahtari(ulkeAdiGoster(ulke.ad, 'en')))
          ..add(aramaAnahtari(ceviri(kitaAnahtari(ulke.kita))));
      } else {
        altBaslik = turkiyeEtiketi;
      }

      girdiler.add(
        _SehirAramaGirdisi(
          sehir: s,
          baslik: baslik,
          altBaslik: altBaslik,
          aramaAnahtarlari: aramaSeti.toList(growable: false),
        ),
      );
    }

    final olusturulan = _SehirAramaIndeksi(
      dil: dil,
      girdiler: girdiler,
      tamEslesmeler: tamEslesmeler,
    );
    _sehirIndeksiOnbellek = olusturulan;
    return olusturulan;
  }

  static void dilSeciciAc({
    required BuildContext context,
    required VoidCallback onDilDegisti,
  }) {
    String arama = '';
    bool seciliyor = false;
    showAppSheet(
      context: context,
      title: ceviri('dil'),
      subtitle: ceviri('dil_alt'),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final aranan = _dilAramaKucukHarf(arama.trim());
            final filtrelenmis = aranan.isEmpty
                ? _dilGirdileri
                : _dilGirdileri
                    .where((g) => g.adKucuk.contains(aranan))
                    .toList(growable: false);

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: _AramaKutusu(
                    hintText: ceviri('dil_ara'),
                    onChanged: (v) => setSheetState(() => arama = v),
                  ),
                ),
                Expanded(
                  child: filtrelenmis.isEmpty
                      ? const Center(
                          child: Icon(
                            Icons.search_off_rounded,
                            color: AppColors.textMuted,
                            size: 32,
                          ),
                        )
                      : Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.surfaceElevated,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                                border: Border.all(color: AppColors.border),
                              ),
                              clipBehavior: Clip.hardEdge,
                              child: ListView.builder(
                                shrinkWrap: true,
                                itemExtent:
                                    MediaQuery.textScalerOf(context).scale(1.0) >
                                            1.0
                                        ? null
                                        : _dilSatirYuksekligi,
                                cacheExtent: 400,
                                itemCount: filtrelenmis.length,
                                itemBuilder: (context, index) {
                                  final girdi = filtrelenmis[index];
                                  final secili =
                                      LanguageManager.current == girdi.kod;
                                  return _DilSatiri(
                                    ad: girdi.ad,
                                    kod: girdi.kod,
                                    secili: secili,
                                    altAyirici: index < filtrelenmis.length - 1,
                                    onTap: () async {
                                      if (seciliyor) return;
                                      seciliyor = true;
                                      try {
                                        await LanguageManager.setLanguage(
                                          girdi.kod,
                                        );
                                        onDilDegisti();
                                        if (sheetContext.mounted) {
                                          Navigator.of(sheetContext).pop();
                                        }
                                      } finally {
                                        seciliyor = false;
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static void sehirSeciciAc({
    required BuildContext context,
    required String seciliSehir,
    required Function(String) onSehirSecildi,
    @visibleForTesting Future<bool> Function()? ayarlariAc,
  }) {
    String arama = '';
    bool konumAraniyor = false;
    String? konumHata;
    bool konumKaliciRed = false;
    var kapandi = false;

    final sonUlke = StorageService.sehirSonUlke();
    String aktifSekme = turkiyeSehirleri.contains(seciliSehir) ? 'turkiye' : 'dunya';
    final indeks = _sehirIndeksiGetir();

    showAppSheet(
      context: context,
      title: ceviri('sehir_sec'),
      subtitle: sehirAdiGoster(seciliSehir),
      heightFactor: 0.84,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final aramaTemiz = arama.trim();
            final aramaBos = aramaTemiz.isEmpty;
            final aramaAnahtar = aramaBos ? '' : aramaAnahtari(aramaTemiz);
            final filtrelenmis = aramaBos
                ? const <_SehirAramaGirdisi>[]
                : indeks.girdiler
                    .where(
                      (g) => g.aramaAnahtarlari.any(
                        (m) => m.contains(aramaAnahtar),
                      ),
                    )
                    .toList(growable: false);
            final ozelVar =
                !aramaBos && !indeks.tamEslesmeler.contains(aramaAnahtar);

            void sec(String sehir) {
              if (kapandi) return;
              kapandi = true;
              final ulke = ulkeBul(sehir);
              if (ulke != null) {
                unawaited(StorageService.saveSehirSonUlke(ulke.ad));
              }
              onSehirSecildi(sehir);
              if (sheetContext.mounted) {
                Navigator.of(sheetContext).pop();
              }
            }

            Future<void> konumBul() async {
              if (kapandi) return;
              setSheetState(() {
                konumAraniyor = true;
                konumHata = null;
                konumKaliciRed = false;
              });
              try {
                final servisAcik = await KonumServisi.servisEtkinMi();
                if (kapandi || !sheetContext.mounted) return;
                if (!servisAcik) {
                  setSheetState(() => konumHata = ceviri('izin_ver'));
                  return;
                }
                KonumIzni izin = await KonumServisi.izinDurumu();
                if (kapandi || !sheetContext.mounted) return;
                if (izin == KonumIzni.reddedildi) {
                  izin = await KonumServisi.izinIste();
                  if (kapandi || !sheetContext.mounted) return;
                }
                if (izin == KonumIzni.izinli) {
                  final KonumBilgisi? pos = await KonumServisi.guncelKonum();
                  if (kapandi || !sheetContext.mounted) return;
                  if (pos != null) {
                    sec(
                      '${pos.lat.toStringAsFixed(2)}, '
                      '${pos.lon.toStringAsFixed(2)}',
                    );
                    return;
                  }
                  setSheetState(() => konumHata = ceviri('izin_ver'));
                } else {
                  if (!kapandi && sheetContext.mounted) {
                    setSheetState(() {
                      konumKaliciRed = izin == KonumIzni.kaliciRed;
                      konumHata = ceviri('izin_ver');
                    });
                  }
                }
              } on TimeoutException {
                if (!kapandi && sheetContext.mounted) {
                  setSheetState(() => konumHata = ceviri('izin_ver'));
                }
              } on KonumServisiKapali {
                if (!kapandi && sheetContext.mounted) {
                  setSheetState(() => konumHata = ceviri('izin_ver'));
                }
              } on KonumIzniYok {
                if (!kapandi && sheetContext.mounted) {
                  setSheetState(() => konumHata = ceviri('izin_ver'));
                }
              } catch (_) {
                if (!kapandi && sheetContext.mounted) {
                  setSheetState(() => konumHata = ceviri('hata_baglanti'));
                }
              } finally {
                if (!kapandi && sheetContext.mounted) {
                  setSheetState(() => konumAraniyor = false);
                }
              }
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: konumAraniyor ? null : konumBul,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.surfaceElevated,
                        foregroundColor: AppColors.gold,
                        side: const BorderSide(color: AppColors.border),
                        minimumSize: const Size(0, 42),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      icon: konumAraniyor
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.gold,
                              ),
                            )
                          : const Icon(Icons.my_location_rounded, size: 17),
                      label: Text(
                        konumAraniyor
                            ? ceviri('yukleniyor')
                            : ceviri('gps_ile_bul'),
                        textDirection: metinYonu,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                if (konumHata != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Container(
                      key: const Key('sehir_secici_konum_hata'),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error.withAlpha(24),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(
                          color: AppColors.error.withAlpha(110),
                        ),
                      ),
                      child: Row(
                        textDirection: metinYonu,
                        children: [
                          const Icon(
                            Icons.location_off_rounded,
                            size: 16,
                            color: AppColors.error,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              konumHata!,
                              textDirection: metinYonu,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (konumKaliciRed)
                            TextButton(
                              key: const Key('sehir_secici_ayarlar_buton'),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(0, 32),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () {
                                (ayarlariAc ?? openAppSettings)();
                              },
                              child: Text(
                                ceviri('ayarlar'),
                                textDirection: metinYonu,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: _AramaKutusu(
                    hintText: ceviri('ara'),
                    maxLength: 80,
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(
                        RegExp(r'[\x00-\x1F\x7F]'),
                      ),
                    ],
                    onChanged: (v) => setSheetState(() {
                      arama = v;
                      konumHata = null;
                      konumKaliciRed = false;
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: _SehirSekmeCubugu(
                    aktifSekme: aktifSekme,
                    onSekmeSec: (sekme) =>
                        setSheetState(() => aktifSekme = sekme),
                  ),
                ),
                Expanded(
                  child: aramaBos
                      ? _SehirListesi(
                          aktifSekme: aktifSekme,
                          seciliSehir: seciliSehir,
                          sonUlke: sonUlke,
                          onSec: sec,
                          onSekmeSec: (sekme) =>
                              setSheetState(() => aktifSekme = sekme),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                          itemExtent:
                              MediaQuery.textScalerOf(context).scale(1.0) > 1.15
                              ? null
                              : _ciftSatirTileYuksekligi,
                          cacheExtent: 400,
                          itemCount: filtrelenmis.length + (ozelVar ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (ozelVar && index == 0) {
                              final ozelAd = _turkceBuyukHarf(aramaTemiz);
                              return _SheetListTile(
                                icon: Icons.add_location_alt_outlined,
                                baslik: '${ceviri('ozel_sehir')}: $ozelAd',
                                baslikYonu: metinYonu,
                                vurgulu: true,
                                onTap: () => sec(ozelAd),
                              );
                            }
                            final girdi =
                                filtrelenmis[ozelVar ? index - 1 : index];
                            return _SheetListTile(
                              icon: Icons.place_outlined,
                              baslik: girdi.baslik,
                              baslikYonu: metinYonu,
                              altBaslik: girdi.altBaslik,
                              secili: seciliSehir == girdi.sehir,
                              onTap: () => sec(girdi.sehir),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static void vakitPenceresiAc({
    required BuildContext context,
    required String seciliSehir,
    required bool yukleniyor,
    required String hataMesaji,
    required Map<String, dynamic> vakitler,
    required KerahatVakitleri kerahat,
    ValueListenable<VakitSheetDurumu>? durumListenable,
  }) {
    final baslangicDurum = VakitSheetDurumu(
      seciliSehir: seciliSehir,
      yukleniyor: yukleniyor,
      hataMesaji: hataMesaji,
      vakitler: vakitler,
      kerahat: kerahat,
    );

    Widget govdeOlustur(VakitSheetDurumu d) {
      if (d.yukleniyor) {
        return const Center(child: CircularProgressIndicator());
      }
      if (d.hataMesaji.isNotEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  color: AppColors.error,
                  size: 32,
                ),
                const SizedBox(height: 12),
                Text(
                  d.hataMesaji,
                  textAlign: TextAlign.center,
                  textDirection: metinYonu,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        );
      }

      final cuma = cumaMi(d.vakitler);
      final gunes = hamVakitSaati(d.vakitler, 'Sunrise', 'gunes');
      final ogle = hamVakitSaati(d.vakitler, 'Dhuhr', 'ogle');
      final aksam = hamVakitSaati(d.vakitler, 'Maghrib', 'aksam');

      final simdi = sehirDuvarSaati(d.vakitler);
      final simdiDakika = simdi.hour * 60 + simdi.minute;
      bool aktif(int? baslangic, int? bitis) {
        if (baslangic == null || bitis == null) return false;
        return baslangic <= bitis
            ? (simdiDakika >= baslangic && simdiDakika < bitis)
            : (simdiDakika >= baslangic || simdiDakika < bitis);
      }

      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        children: [
          for (var i = 0; i < vakitAnahtarlari.length; i++)
            _VakitSatiriYeni(
              ikon: vakitIkonlari[i],
              baslik: vakitEtiketi(i, cuma: cuma),
              saat: vakitSaat(d.vakitler, i),
              vurgulu: i == 2 && cuma,
            ),
          if (!d.kerahat.bosMu) ...[
            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 14),
            Text(
              ceviri('kerahat_baslik'),
              textDirection: metinYonu,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            _VakitSatiriYeni(
              ikon: Icons.wb_sunny_outlined,
              baslik: ceviri('kerahat_sabah'),
              saat:
                  '${saatGoster(gunes)} – ${saatGoster(d.kerahat.sabahBitis)}',
              vurgulu: aktif(
                dakikaDegeri(gunes),
                dakikaDegeri(d.kerahat.sabahBitis),
              ),
            ),
            _VakitSatiriYeni(
              ikon: Icons.wb_sunny_rounded,
              baslik: ceviri('kerahat_ogle'),
              saat:
                  '${saatGoster(d.kerahat.ogleBaslangic)} – ${saatGoster(ogle)}',
              vurgulu: aktif(
                dakikaDegeri(d.kerahat.ogleBaslangic),
                dakikaDegeri(ogle),
              ),
            ),
            _VakitSatiriYeni(
              ikon: Icons.nights_stay_outlined,
              baslik: ceviri('kerahat_aksam'),
              saat:
                  '${saatGoster(d.kerahat.aksamBaslangic)} – ${saatGoster(aksam)}',
              vurgulu: aktif(
                dakikaDegeri(d.kerahat.aksamBaslangic),
                dakikaDegeri(aksam),
              ),
            ),
          ],
        ],
      );
    }

    showAppSheet(
      context: context,
      title: ceviri('vakitler'),
      subtitle: sehirAdiGoster(seciliSehir),
      heightFactor: 0.82,
      builder: (sheetContext) {
        if (durumListenable == null) {
          return govdeOlustur(baslangicDurum);
        }
        return ValueListenableBuilder<VakitSheetDurumu>(
          valueListenable: durumListenable,
          builder: (_, durum, _) => govdeOlustur(durum),
        );
      },
    );
  }

  static void bildirimSecenekleriGoster(
    BuildContext scaffoldContext, {
    Map<String, dynamic>? vakitler,
  }) {
    showAppSheet(
      context: scaffoldContext,
      title: ceviri('bildirim_secenekleri'),
      subtitle: ceviri('bildirim_secenekleri_alt'),
      heightFactor: 0.86,
      builder: (sheetContext) => _BildirimSecenekleriIcerigi(
        scaffoldContext: scaffoldContext,
        sheetContext: sheetContext,
        vakitler: vakitler,
      ),
    );
  }
}

class _BildirimSecenekleriIcerigi extends StatefulWidget {
  final BuildContext scaffoldContext;
  final BuildContext sheetContext;
  final Map<String, dynamic>? vakitler;

  const _BildirimSecenekleriIcerigi({
    required this.scaffoldContext,
    required this.sheetContext,
    this.vakitler,
  });

  @override
  State<_BildirimSecenekleriIcerigi> createState() =>
      _BildirimSecenekleriIcerigiState();
}

class _BildirimSecenekleriIcerigiState extends State<_BildirimSecenekleriIcerigi>
    with WidgetsBindingObserver {
  late final Set<int> _kapali;
  late bool _sessiz;
  late int _sessizBaslangic;
  late int _sessizBitis;
  IzinDurumu _izinDurumu = IzinDurumu.tamam;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _kapali = StorageService.kapaliVakitlerSync();
    _sessiz = StorageService.sessizSaatlerAcik();
    _sessizBaslangic = StorageService.sessizBaslangicDakika();
    _sessizBitis = StorageService.sessizBitisDakika();
    unawaited(_izinDurumunuYenile(yenidenPlanlaGerekirse: false));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_izinDurumunuYenile(yenidenPlanlaGerekirse: true));
    }
  }

  bool get _vakitVarMi =>
      widget.vakitler != null && widget.vakitler!.isNotEmpty;

  bool _aksiyonKapandi = false;
  bool _saatSeciliyor = false;
  bool _sessizDegisiyor = false;
  final Set<int> _degisenVakitler = <int>{};

  Future<bool> _yenidenPlanla() async {
    var vakitler = widget.vakitler;
    if (vakitler == null || vakitler.isEmpty) {
      final sehir =
          (StorageService.loadAllSync()['city'] as String?)?.trim() ?? '';
      if (sehir.isNotEmpty && sehir != StorageService.varsayilanSehir) {
        vakitler = await PrayerService.cachedPrayerTimes(
          sehir,
          anyDate: true,
        );
      }
    }
    if (vakitler == null || vakitler.isEmpty) return true;
    try {
      await NotificationService.schedulePrayerNotifications(
        Map<String, dynamic>.from(vakitler),
        force: true,
      );
      return true;
    } catch (e) {
      debugPrint('Bildirimler yeniden planlanamadı: $e');
      return false;
    }
  }

  Future<void> _izinDurumunuYenile({
    required bool yenidenPlanlaGerekirse,
  }) async {
    final onceki = _izinDurumu;
    final yeni = await NotificationService.izinDurumu();
    if (!mounted) return;
    if (yeni != _izinDurumu) {
      setState(() => _izinDurumu = yeni);
    }
    if (yenidenPlanlaGerekirse &&
        onceki != IzinDurumu.tamam &&
        yeni == IzinDurumu.tamam &&
        _vakitVarMi) {
      await _yenidenPlanla();
    }
  }

  Future<void> _sessizSaatSec(bool baslangicMi) async {
    if (_saatSeciliyor) return;
    _saatSeciliyor = true;
    try {
      final mevcut = baslangicMi ? _sessizBaslangic : _sessizBitis;
      final secilen = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: mevcut ~/ 60, minute: mevcut % 60),
      );
      if (!mounted || secilen == null) return;
      final dakika = secilen.hour * 60 + secilen.minute;
      setState(() {
        if (baslangicMi) {
          _sessizBaslangic = dakika;
        } else {
          _sessizBitis = dakika;
        }
      });
      await StorageService.saveSessizAraligi(_sessizBaslangic, _sessizBitis);
      await _yenidenPlanla();
    } finally {
      _saatSeciliyor = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final vakitlerYerel = widget.vakitler;
    final cuma = vakitlerYerel == null ? false : cumaMi(vakitlerYerel);
    final bildirimEksik = _izinDurumu == IzinDurumu.bildirimYok;
    final tamAlarmEksik = _izinDurumu == IzinDurumu.tamAlarmYok;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        _BolumEtiketi(ceviri('tum_vakitler')),
        _GrupKarti(
          children: [
            for (var i = 0; i < vakitAnahtarlari.length; i++)
              _AyarSatiri(
                icon: vakitIkonlari[i],
                baslik: vakitEtiketi(i, cuma: cuma),
                altBaslik: vakitlerYerel == null
                    ? null
                    : vakitSaat(vakitlerYerel, i),
                altBaslikYonu: TextDirection.ltr,
                deger: !_kapali.contains(i),
                onChanged: (acik) async {
                  if (_degisenVakitler.contains(i)) return;
                  _degisenVakitler.add(i);
                  try {
                    setState(() {
                      if (acik) {
                        _kapali.remove(i);
                      } else {
                        _kapali.add(i);
                      }
                    });
                    await StorageService.saveKapaliVakitler(_kapali);
                    if (!acik && !_vakitVarMi) {
                      try {
                        if (_kapali.length == vakitAnahtarlari.length) {
                          await NotificationService.cancelPrayerNotifications();
                        } else {
                          await NotificationService.cancelVakitNotification(i);
                        }
                      } catch (e) {
                        debugPrint('Bildirim iptal edilemedi: $e');
                      }
                    } else {
                      await _yenidenPlanla();
                    }
                  } finally {
                    _degisenVakitler.remove(i);
                  }
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        _GrupKarti(
          children: [
            _AyarSatiri(
              icon: Icons.nightlight_round,
              baslik: ceviri('sessiz_saatler'),
              altBaslik:
                  '${dakikaGoster(_sessizBaslangic)} – '
                  '${dakikaGoster(_sessizBitis)}',
              altBaslikYonu: TextDirection.ltr,
              deger: _sessiz,
              onChanged: (acik) async {
                if (_sessizDegisiyor) return;
                _sessizDegisiyor = true;
                try {
                  setState(() => _sessiz = acik);
                  await StorageService.saveSessizSaatler(acik);
                  await _yenidenPlanla();
                } finally {
                  _sessizDegisiyor = false;
                }
              },
            ),
            if (_sessiz)
              _SessizAralikSatiri(
                baslangic: _sessizBaslangic,
                bitis: _sessizBitis,
                onBaslangicSec: () => _sessizSaatSec(true),
                onBitisSec: () => _sessizSaatSec(false),
              ),
            if (bildirimEksik)
              _GrupAksiyonSatiri(
                key: const Key('bildirim_izni_satiri'),
                icon: Icons.notifications_off_outlined,
                baslik: ceviri('bildirim_izni_yok'),
                altBaslik: ceviri('izin_aciklama'),
                vurgulu: true,
                onTap: () async {
                  await NotificationService.requestPermissions();
                  if (!mounted) return;
                  await _izinDurumunuYenile(yenidenPlanlaGerekirse: true);
                  if (!mounted) return;
                  if (_izinDurumu == IzinDurumu.bildirimYok) {
                    await NotificationService.ayarlariAc();
                  }
                },
              ),
            _GrupAksiyonSatiri(
              key: const Key('bildirim_tam_alarm_satiri'),
              icon: Icons.alarm_on_outlined,
              baslik: ceviri('tam_alarm_izni'),
              altBaslik: bildirimEksik
                  ? ceviri('bildirim_izni_yok')
                  : tamAlarmEksik
                      ? ceviri('tam_alarm_izni_yok')
                      : ceviri('tam_alarm_izni_acik'),
              vurgulu: bildirimEksik || tamAlarmEksik,
              onTap: () async {
                final acildi = await NotificationService.tamAlarmIzniIste();
                if (!mounted) return;
                await _izinDurumunuYenile(yenidenPlanlaGerekirse: false);
                if (acildi && _vakitVarMi) {
                  await _yenidenPlanla();
                }
              },
            ),
            _GrupAksiyonSatiri(
              icon: Icons.battery_saver_outlined,
              baslik: ceviri('pil_ayarlari'),
              altBaslik: ceviri('izin_aciklama'),
              onTap: openAppSettings,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _BolumEtiketi(ceviri('bildirim')),
        _GrupKarti(
          children: [
            if (_vakitVarMi)
              _GrupAksiyonSatiri(
                icon: Icons.notifications_active_outlined,
                baslik: ceviri('alarmlari_yenile'),
                altBaslik: ceviri('alarmlari_yenile_alt'),
                vurgulu: true,
                onTap: () async {
                  if (_aksiyonKapandi) return;
                  _aksiyonKapandi = true;
                  if (widget.sheetContext.mounted) {
                    Navigator.of(widget.sheetContext).pop();
                  }
                  final basarili = await _yenidenPlanla();
                  if (widget.scaffoldContext.mounted) {
                    ScaffoldMessenger.of(widget.scaffoldContext).showSnackBar(
                      SnackBar(
                        content: Text(
                          ceviri(basarili ? 'alarm_kuruldu' : 'hata'),
                          textDirection: metinYonu,
                        ),
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                },
              ),
            _GrupAksiyonSatiri(
              icon: Icons.notifications_outlined,
              baslik: ceviri('simdi_at'),
              onTap: () {
                if (_aksiyonKapandi) return;
                _aksiyonKapandi = true;
                if (widget.sheetContext.mounted) {
                  Navigator.of(widget.sheetContext).pop();
                }
                unawaited(
                  NotificationService.sendInstantNotification().catchError(
                    (e) => debugPrint('Anlık bildirim gönderilemedi: $e'),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _AramaKutusu extends StatefulWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;

  const _AramaKutusu({
    required this.hintText,
    required this.onChanged,
    this.maxLength,
    this.inputFormatters,
  });

  @override
  State<_AramaKutusu> createState() => _AramaKutusuState();
}

class _AramaKutusuState extends State<_AramaKutusu> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  bool _bosMu = true;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _temizle() {
    _debounce?.cancel();
    _controller.clear();
    if (!_bosMu) {
      setState(() => _bosMu = true);
    }
    widget.onChanged('');
  }

  void _degisti(String v) {
    final yeniBosMu = v.isEmpty;
    if (yeniBosMu != _bosMu) {
      setState(() => _bosMu = yeniBosMu);
    }
    _debounce?.cancel();
    if (yeniBosMu) {
      widget.onChanged('');
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 80), () {
      if (mounted) widget.onChanged(v);
    });
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textDirection: metinYonu,
      maxLength: widget.maxLength,
      inputFormatters: widget.inputFormatters,
      onChanged: _degisti,
      decoration: InputDecoration(
        isDense: true,
        counterText: widget.maxLength != null ? '' : null,
        hintText: widget.hintText,
        hintTextDirection: metinYonu,
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        suffixIcon: _bosMu
            ? null
            : IconButton(
                onPressed: _temizle,
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
      ),
    );
  }
}

class _BolumEtiketi extends StatelessWidget {
  final String metin;

  const _BolumEtiketi(this.metin);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        metin,
        textDirection: metinYonu,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.25,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

class _GrupKarti extends StatelessWidget {
  final List<Widget> children;

  const _GrupKarti({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.hardEdge,
      child: Material(
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _GrupAksiyonSatiri extends StatelessWidget {
  final IconData icon;
  final String baslik;
  final String? altBaslik;
  final bool vurgulu;
  final VoidCallback onTap;

  const _GrupAksiyonSatiri({
    super.key,
    required this.icon,
    required this.baslik,
    this.altBaslik,
    this.vurgulu = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: AppColors.gold.withAlpha(14),
      highlightColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(
                icon,
                size: 19,
                color: vurgulu ? AppColors.gold : AppColors.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      baslik,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: metinYonu,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: vurgulu
                            ? AppColors.goldBright
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (altBaslik != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        altBaslik!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textDirection: metinYonu,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DilSatiri extends StatelessWidget {
  final String ad;
  final String kod;
  final bool secili;
  final bool altAyirici;
  final VoidCallback onTap;

  const _DilSatiri({
    required this.ad,
    required this.kod,
    required this.secili,
    required this.altAyirici,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final adYonu = const {'ar', 'fa', 'ur'}.contains(kod)
        ? TextDirection.rtl
        : TextDirection.ltr;
    return InkWell(
      onTap: onTap,
      splashColor: AppColors.gold.withAlpha(16),
      highlightColor: Colors.transparent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: secili ? AppColors.gold.withAlpha(16) : Colors.transparent,
          border: altAyirici
              ? const Border(bottom: BorderSide(color: AppColors.border))
              : null,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDialogs._dilSatirYuksekligi,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  ad,
                  textDirection: adYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: secili ? FontWeight.w600 : FontWeight.w500,
                    color:
                        secili ? AppColors.goldBright : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color:
                      secili ? AppColors.gold.withAlpha(22) : AppColors.surface,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  kod.toUpperCase(),
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: secili ? AppColors.gold : AppColors.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (secili) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.gold,
                  size: 19,
                ),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _SessizAralikSatiri extends StatelessWidget {
  final int baslangic;
  final int bitis;
  final VoidCallback onBaslangicSec;
  final VoidCallback onBitisSec;

  const _SessizAralikSatiri({
    required this.baslangic,
    required this.bitis,
    required this.onBaslangicSec,
    required this.onBitisSec,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 46),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 7, 12, 7),
        child: Row(
          children: [
            Icon(
              Icons.schedule_rounded,
              size: 18,
              color: AppColors.gold,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                ceviri('sessiz_aralik'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textDirection: metinYonu,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            _SaatRozeti(
              saat: dakikaGoster(baslangic),
              onTap: onBaslangicSec,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 5),
              child: Text(
                '–',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            _SaatRozeti(
              saat: dakikaGoster(bitis),
              onTap: onBitisSec,
            ),
          ],
        ),
      ),
    );
  }
}

class _SaatRozeti extends StatelessWidget {
  final String saat;
  final VoidCallback onTap;

  const _SaatRozeti({required this.saat, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.gold.withAlpha(16),
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          child: Text(
            saat,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.gold,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _AyarSatiri extends StatelessWidget {
  final IconData icon;
  final String baslik;
  final String? altBaslik;
  final TextDirection? altBaslikYonu;
  final bool deger;
  final ValueChanged<bool> onChanged;

  const _AyarSatiri({
    required this.icon,
    required this.baslik,
    this.altBaslik,
    this.altBaslikYonu,
    required this.deger,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: deger ? AppColors.gold.withAlpha(8) : Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 10, 6),
          child: Row(
            children: [
              Icon(
                icon,
                size: 19,
                color: deger ? AppColors.gold : AppColors.textMuted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      baslik,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: metinYonu,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: deger
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                    if (altBaslik != null) ...[
                      const SizedBox(height: 1),
                      Text(
                        altBaslik!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: altBaslikYonu ?? metinYonu,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Transform.scale(
                scale: 0.88,
                alignment: AlignmentDirectional.centerEnd,
                child: Switch.adaptive(
                  value: deger,
                  onChanged: onChanged,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  activeTrackColor: AppColors.gold.withAlpha(120),
                  activeThumbColor: AppColors.gold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetListTile extends StatelessWidget {
  final IconData icon;
  final String baslik;
  final TextDirection? baslikYonu;
  final String? altBaslik;
  final bool secili;
  final bool vurgulu;
  final VoidCallback onTap;

  const _SheetListTile({
    required this.icon,
    required this.baslik,
    this.baslikYonu,
    this.altBaslik,
    this.secili = false,
    this.vurgulu = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final renk = vurgulu ? AppColors.goldBright : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: secili ? AppColors.gold.withAlpha(14) : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.hardEdge,
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.gold.withAlpha(14),
          highlightColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: secili || vurgulu
                          ? AppColors.gold.withAlpha(20)
                          : AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(
                      icon,
                      size: 16,
                      color: secili || vurgulu
                          ? AppColors.gold
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          baslik,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: baslikYonu ?? metinYonu,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: renk,
                          ),
                        ),
                        if (altBaslik != null) ...[
                          const SizedBox(height: 1),
                          Text(
                            altBaslik!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: metinYonu,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (secili)
                    Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.gold,
                      size: 19,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VakitSatiriYeni extends StatelessWidget {
  final IconData ikon;
  final String baslik;
  final String saat;
  final bool vurgulu;

  const _VakitSatiriYeni({
    required this.ikon,
    required this.baslik,
    required this.saat,
    this.vurgulu = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: vurgulu
            ? AppColors.gold.withAlpha(12)
            : AppColors.surfaceElevated.withAlpha(140),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: vurgulu ? AppColors.gold.withAlpha(70) : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            ikon,
            size: 17,
            color: vurgulu ? AppColors.gold : AppColors.textMuted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              baslik,
              textDirection: metinYonu,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: vurgulu ? FontWeight.w600 : FontWeight.w500,
                color:
                    vurgulu ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            saat,
            textDirection: TextDirection.ltr,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: vurgulu ? AppColors.gold : AppColors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  fontSize: 14,
                ),
          ),
        ],
      ),
    );
  }
}

class _SehirSekmeCubugu extends StatelessWidget {
  final String aktifSekme;
  final ValueChanged<String> onSekmeSec;

  const _SehirSekmeCubugu({
    required this.aktifSekme,
    required this.onSekmeSec,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SehirSekmeDugmesi(
              key: const Key('sehir_sekme_dunya'),
              icon: Icons.public_rounded,
              etiket: ceviri('dunya'),
              secili: aktifSekme == 'dunya',
              onTap: () => onSekmeSec('dunya'),
            ),
          ),
          const SizedBox(width: 3),
          Expanded(
            child: _SehirSekmeDugmesi(
              key: const Key('sehir_sekme_turkiye'),
              icon: Icons.flag_outlined,
              etiket: ceviri('turkiye'),
              sayi: '${turkiyeSehirleri.length}',
              secili: aktifSekme == 'turkiye',
              onTap: () => onSekmeSec('turkiye'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SehirSekmeDugmesi extends StatelessWidget {
  final IconData icon;
  final String etiket;
  final String? sayi;
  final bool secili;
  final VoidCallback onTap;

  const _SehirSekmeDugmesi({
    super.key,
    required this.icon,
    required this.etiket,
    this.sayi,
    required this.secili,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: secili ? AppColors.gold.withAlpha(20) : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.gold.withAlpha(14),
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: secili ? AppColors.gold : AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  etiket,
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: secili ? AppColors.gold : AppColors.textSecondary,
                  ),
                ),
              ),
              if (sayi != null) ...[
                const SizedBox(width: 4),
                Text(
                  '($sayi)',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: secili ? AppColors.gold : AppColors.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SehirListesi extends StatefulWidget {
  final String aktifSekme;
  final String seciliSehir;
  final String? sonUlke;
  final ValueChanged<String> onSec;
  final ValueChanged<String> onSekmeSec;

  const _SehirListesi({
    required this.aktifSekme,
    required this.seciliSehir,
    required this.sonUlke,
    required this.onSec,
    required this.onSekmeSec,
  });

  @override
  State<_SehirListesi> createState() => _SehirListesiState();
}

enum _DunyaSatirTuru { kita, ulke, sehir }

class _DunyaSatir {
  final _DunyaSatirTuru tur;
  final Kita? kita;
  final DunyaUlke? ulke;
  final String? sehir;

  const _DunyaSatir.kita(this.kita)
      : tur = _DunyaSatirTuru.kita,
        ulke = null,
        sehir = null;

  const _DunyaSatir.ulke(this.ulke)
      : tur = _DunyaSatirTuru.ulke,
        kita = null,
        sehir = null;

  const _DunyaSatir.sehir(this.sehir)
      : tur = _DunyaSatirTuru.sehir,
        kita = null,
        ulke = null;
}

class _SehirListesiState extends State<_SehirListesi> {
  final Set<Kita> _kapaliKitalar = <Kita>{};

  @override
  Widget build(BuildContext context) {
    if (widget.aktifSekme == 'dunya') {
      return _dunyaListesi(context);
    }
    return _turkiyeListesi(context);
  }

  Widget _turkiyeListesi(BuildContext context) {
    final buyukMetin = MediaQuery.textScalerOf(context).scale(1.0) > 1.0;
    return CustomScrollView(
      key: const PageStorageKey<String>('sehir_liste_turkiye'),
      cacheExtent: 400,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
          sliver: buyukMetin
              ? SliverList.builder(
                  itemCount: turkiyeSehirleri.length,
                  itemBuilder: (context, index) =>
                      _sehirSatiri(turkiyeSehirleri[index]),
                )
              : SliverFixedExtentList(
                  itemExtent: AppDialogs._tekSatirTileYuksekligi,
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _sehirSatiri(turkiyeSehirleri[index]),
                    childCount: turkiyeSehirleri.length,
                  ),
                ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
          sliver: SliverToBoxAdapter(
            child: _dunyaGecisSatiri(context),
          ),
        ),
      ],
    );
  }

  Widget _dunyaListesi(BuildContext context) {
    final ogeler = <_DunyaSatir>[];
    for (final kita in kitaSirasi) {
      ogeler.add(_DunyaSatir.kita(kita));
      if (_kapaliKitalar.contains(kita)) continue;
      for (final ulke in dunyaUlkeleri) {
        if (ulke.kita != kita) continue;
        ogeler.add(_DunyaSatir.ulke(ulke));
        for (final sehir in ulke.sehirler) {
          ogeler.add(_DunyaSatir.sehir(sehir));
        }
      }
    }

    return CustomScrollView(
      key: const PageStorageKey<String>('sehir_liste_dunya'),
      cacheExtent: 400,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          sliver: SliverList.builder(
            itemCount: ogeler.length,
            itemBuilder: (context, index) {
              final oge = ogeler[index];
              switch (oge.tur) {
                case _DunyaSatirTuru.kita:
                  return _kitaBasligi(oge.kita!);
                case _DunyaSatirTuru.ulke:
                  return _ulkeBasligi(oge.ulke!);
                case _DunyaSatirTuru.sehir:
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(start: 16),
                    child: RepaintBoundary(child: _sehirSatiri(oge.sehir!)),
                  );
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _dunyaGecisSatiri(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        key: const Key('sehir_dunya_gecis'),
        onTap: () => widget.onSekmeSec('dunya'),
        splashColor: AppColors.gold.withAlpha(14),
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            children: [
              Icon(
                Icons.public_rounded,
                size: 19,
                color: AppColors.gold,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ceviri('dunya'),
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kitaBasligi(Kita kita) {
    final acik = !_kapaliKitalar.contains(kita);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() {
          if (!_kapaliKitalar.add(kita)) _kapaliKitalar.remove(kita);
        }),
        splashColor: AppColors.gold.withAlpha(12),
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 8, 8),
          child: Row(
            children: [
              Icon(
                acik ? Icons.expand_more_rounded : Icons.chevron_right_rounded,
                size: 19,
                color: AppColors.gold,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  ceviri(kitaAnahtari(kita)),
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ulkeBasligi(DunyaUlke ulke) {
    final vurgulu = widget.sonUlke == ulke.ad;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        key: Key('sehir_ulke_${ulke.ad}'),
        onTap: ulke.sehirler.isEmpty
            ? null
            : () => widget.onSec(ulke.sehirler.first),
        splashColor: AppColors.gold.withAlpha(14),
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 10, 12, 6),
          child: Row(
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: vurgulu ? AppColors.gold : AppColors.textMuted,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  ulkeAdiGoster(ulke.ad),
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: vurgulu ? AppColors.gold : AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sehirSatiri(String sehir) {
    return _SheetListTile(
      icon: Icons.place_outlined,
      baslik: sehirAdiGoster(sehir),
      baslikYonu: metinYonu,
      secili: widget.seciliSehir == sehir,
      onTap: () => widget.onSec(sehir),
    );
  }
}
