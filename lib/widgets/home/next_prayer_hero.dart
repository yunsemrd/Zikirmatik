import 'dart:async';

import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../clock_service.dart';
import '../../languages.dart';
import '../../saat_format.dart';
import '../../sonraki_vakit.dart';
import '../../storage_service.dart';
import '../../theme/app_theme.dart';
import '../common/app_card.dart';
import 'prayer_display.dart';

@visibleForTesting
DateTime oncekiVakitZamaniHesapla(
  DateTime simdi,
  DateTime sonrakiZaman,
  int oncekiDakika,
) {
  final saat = oncekiDakika ~/ 60;
  final dakika = oncekiDakika % 60;
  if (simdi is tz.TZDateTime) {
    final aday = tz.TZDateTime(
      simdi.location,
      simdi.year,
      simdi.month,
      simdi.day,
      saat,
      dakika,
    );
    if (!aday.isBefore(sonrakiZaman)) {
      return tz.TZDateTime(
        simdi.location,
        simdi.year,
        simdi.month,
        simdi.day - 1,
        saat,
        dakika,
      );
    }
    return aday;
  }
  final aday = DateTime(
    simdi.year,
    simdi.month,
    simdi.day,
    saat,
    dakika,
  );
  if (!aday.isBefore(sonrakiZaman)) {
    return DateTime(
      simdi.year,
      simdi.month,
      simdi.day - 1,
      saat,
      dakika,
    );
  }
  return aday;
}

class NextPrayerHero extends StatefulWidget {
  final Map<String, dynamic> vakitler;
  final bool yukleniyor;
  final String hataMesaji;
  final String seciliSehir;
  final bool sehirBekleniyor;
  final VoidCallback onRetry;
  final VoidCallback? onSelectCity;
  final VoidCallback onTap;
  final DateTime Function()? simdiGetir;

  const NextPrayerHero({
    super.key,
    required this.vakitler,
    required this.yukleniyor,
    required this.hataMesaji,
    required this.seciliSehir,
    this.sehirBekleniyor = false,
    required this.onRetry,
    this.onSelectCity,
    required this.onTap,
    this.simdiGetir,
  });

  @override
  State<NextPrayerHero> createState() => _NextPrayerHeroState();
}

class _NextPrayerHeroState extends State<NextPrayerHero>
    with WidgetsBindingObserver {
  SonrakiVakit? _sonraki;

  DateTime? _oncekiZaman;

  DateTime? _ramazanHedef;
  String? _ramazanAnahtar;

  bool _cuma = false;

  Duration _sehirOfset = Duration.zero;

  Timer? _vakitGecisTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _verileriHesapla();
  }

  @override
  void didUpdateWidget(covariant NextPrayerHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.vakitler, widget.vakitler) ||
        oldWidget.yukleniyor != widget.yukleniyor ||
        oldWidget.hataMesaji != widget.hataMesaji) {
      _verileriHesapla();
    }
  }

  @override
  void dispose() {
    _vakitGecisTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _hesapla();
  }

  void _hesapla() {
    if (!mounted) return;
    setState(_verileriHesapla);
  }

  void _verileriHesapla() {
    _vakitGecisTimer?.cancel();

    if (!mounted || widget.vakitler.isEmpty) {
      _sonraki = null;
      _oncekiZaman = null;
      _ramazanHedef = null;
      _ramazanAnahtar = null;
      return;
    }

    final cihazSimdi = (widget.simdiGetir ?? DateTime.now)();
    final cihazSaniye = DateTime(
      cihazSimdi.year,
      cihazSimdi.month,
      cihazSimdi.day,
      cihazSimdi.hour,
      cihazSimdi.minute,
      cihazSimdi.second,
    );
    final simdi = sehirDuvarSaati(widget.vakitler, simdi: cihazSaniye);
    _sehirOfset = simdi.difference(cihazSaniye);

    final sonraki = sonrakiVakitHesapla(widget.vakitler, simdi);
    DateTime? oncekiZaman;

    if (sonraki != null) {
      final oncekiIndex = (sonraki.index + vakitAnahtarlari.length - 1) %
          vakitAnahtarlari.length;
      final oncekiDakika = dakikaDegeri(
        widget.vakitler[vakitAnahtarlari[oncekiIndex]] ??
            widget.vakitler[vakitYedekAnahtarlari[oncekiIndex]],
      );
      if (oncekiDakika != null) {
        oncekiZaman = oncekiVakitZamaniHesapla(
          simdi,
          sonraki.zaman,
          oncekiDakika,
        );
      }
    }

    DateTime? ramazanHedef;
    String? ramazanAnahtar;
    final imsakDk =
        dakikaDegeri(widget.vakitler['Fajr'] ?? widget.vakitler['imsak']);
    final iftarDk =
        dakikaDegeri(widget.vakitler['Maghrib'] ?? widget.vakitler['aksam']);
    if (imsakDk != null && iftarDk != null) {
      DateTime tarihOlustur(int gunOfset, int toplamDk) {
        final saat = toplamDk ~/ 60;
        final dakika = toplamDk % 60;
        if (simdi is tz.TZDateTime) {
          return tz.TZDateTime(
            simdi.location,
            simdi.year,
            simdi.month,
            simdi.day + gunOfset,
            saat,
            dakika,
          );
        }
        return DateTime(
          simdi.year,
          simdi.month,
          simdi.day + gunOfset,
          saat,
          dakika,
        );
      }

      final adaylar = <(DateTime zaman, String anahtar)>[
        (tarihOlustur(0, imsakDk), 'sahur'),
        (tarihOlustur(0, iftarDk), 'iftar'),
        (tarihOlustur(1, imsakDk), 'sahur'),
        (tarihOlustur(1, iftarDk), 'iftar'),
      ]..sort((a, b) => a.$1.compareTo(b.$1));

      for (final aday in adaylar) {
        if (aday.$1.isAfter(simdi)) {
          ramazanHedef = aday.$1;
          ramazanAnahtar = aday.$2;
          break;
        }
      }
    }

    _sonraki = sonraki;
    _oncekiZaman = oncekiZaman;
    _ramazanHedef = ramazanHedef;
    _ramazanAnahtar = ramazanAnahtar;
    _cuma = cumaMi(widget.vakitler);

    if (sonraki != null) {
      final kalan = sonraki.zaman.difference(simdi);
      _vakitGecisTimer = Timer(
        kalan.isNegative
            ? const Duration(seconds: 1)
            : kalan + const Duration(seconds: 1),
        _hesapla,
      );
    }
  }

  Widget _durumKarti({
    required Widget icon,
    required String baslik,
    Widget? altAksiyon,
  }) {
    return AppCard(
      onTap: altAksiyon == null ? widget.onTap : null,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        children: [
          icon,
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              baslik,
              textDirection: metinYonu,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (altAksiyon != null) ...[
            const SizedBox(width: 10),
            Flexible(
              flex: 0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 148),
                child: altAksiyon,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.sehirBekleniyor) {
      return _durumKarti(
        icon: const Icon(
          Icons.location_on_outlined,
          color: AppColors.textSecondary,
          size: 22,
        ),
        baslik: ceviri('vakitler_icin_sehir_sec'),
        altAksiyon: TextButton(
          onPressed: widget.onSelectCity ?? widget.onRetry,
          child: Text(
            ceviri('sehir_sec'),
            textDirection: metinYonu,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    if (widget.yukleniyor) {
      return _durumKarti(
        icon: const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        baslik: ceviri('yukleniyor'),
      );
    }

    if (widget.hataMesaji.isNotEmpty) {
      return _durumKarti(
        icon: const Icon(
          Icons.cloud_off_rounded,
          color: AppColors.error,
          size: 22,
        ),
        baslik: widget.hataMesaji,
        altAksiyon: TextButton(
          onPressed: widget.onRetry,
          child: Text(
            ceviri('tekrar_dene'),
            textDirection: metinYonu,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    final sonraki = _sonraki;
    if (sonraki == null) {
      return _durumKarti(
        icon: const Icon(
          Icons.schedule_rounded,
          color: AppColors.textSecondary,
          size: 22,
        ),
        baslik: ceviri('hata_vakit'),
        altAksiyon: TextButton(
          onPressed: widget.onRetry,
          child: Text(
            ceviri('tekrar_dene'),
            textDirection: metinYonu,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    final zaman = sonraki.zaman;
    final saatMetni =
        saatGoster('${ikiHane(zaman.hour)}:${ikiHane(zaman.minute)}');
    final ramazanGoster = StorageService.ramazanModu() &&
        _ramazanHedef != null &&
        _ramazanAnahtar != null;
    const saniyeGoster = true;

    return AppCard(
      onTap: widget.onTap,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ceviri('sonraki_vakit'),
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                ),
              ),
              if (ramazanGoster) ...[
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 175),
                    child: RepaintBoundary(
                      child: _RamazanKalanYazisi(
                        anahtar: _ramazanAnahtar!,
                        bitis: _ramazanHedef!,
                        ofset: _sehirOfset,
                        saniyeGoster: saniyeGoster,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vakitEtiketi(sonraki.index, cuma: _cuma),
                      textDirection: metinYonu,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontSize: 23),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      saatMetni,
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                        fontFeatures: const [
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              RepaintBoundary(
                child: _KalanYazisi(
                  bitis: zaman,
                  ofset: _sehirOfset,
                  saniyeGoster: saniyeGoster,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          RepaintBoundary(
            child: _IlerlemeCubugu(
              baslangic: _oncekiZaman,
              bitis: zaman,
              ofset: _sehirOfset,
            ),
          ),
        ],
      ),
    );
  }
}

class _RamazanKalanYazisi extends StatelessWidget {
  final String anahtar;
  final DateTime bitis;
  final Duration ofset;
  final bool saniyeGoster;

  const _RamazanKalanYazisi({
    required this.anahtar,
    required this.bitis,
    required this.ofset,
    required this.saniyeGoster,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<DateTime>(
      valueListenable: saniyeGoster
          ? ClockService.instance.simdi
          : ClockService.instance.dakika,
      builder: (context, cihazSimdi, _) {
        final kalan = bitis.difference(cihazSimdi.add(ofset));
        final metin =
            '${ceviri(anahtar)} · ${kalanMetni(kalan, saniyeGoster: saniyeGoster)}';
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.nights_stay_rounded,
              size: 12,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                metin,
                textDirection: metinYonu,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  fontFeatures: const [
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _KalanYazisi extends StatelessWidget {
  final DateTime bitis;
  final Duration ofset;
  final bool saniyeGoster;

  const _KalanYazisi({
    required this.bitis,
    required this.ofset,
    required this.saniyeGoster,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<DateTime>(
      valueListenable: saniyeGoster
          ? ClockService.instance.simdi
          : ClockService.instance.dakika,
      builder: (context, cihazSimdi, _) {
        final kalan = bitis.difference(cihazSimdi.add(ofset));
        final metin = kalanMetni(kalan, saniyeGoster: saniyeGoster);
        return Semantics(
          label: ceviri('kalan_sure'),
          value: metin,
          child: Text(
            metin,
            textDirection: TextDirection.ltr,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppColors.goldBright,
              fontFeatures: const [
                FontFeature.tabularFigures(),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _IlerlemeCubugu extends StatelessWidget {
  final DateTime? baslangic;
  final DateTime bitis;
  final Duration ofset;

  const _IlerlemeCubugu({
    required this.baslangic,
    required this.bitis,
    required this.ofset,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<DateTime>(
      valueListenable: ClockService.instance.dakika,
      builder: (context, cihazSimdi, _) {
        var ilerleme = 0.0;
        final bas = baslangic;
        if (bas != null) {
          final toplam = bitis.difference(bas).inSeconds;
          if (toplam > 0) {
            final gecen = cihazSimdi.add(ofset).difference(bas).inSeconds;
            ilerleme = (gecen / toplam).clamp(0.0, 1.0);
          }
        }

        return LinearProgressIndicator(
          value: ilerleme,
          minHeight: 2,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          backgroundColor: AppColors.border,
          valueColor: AlwaysStoppedAnimation<Color>(
            AppColors.gold,
          ),
        );
      },
    );
  }
}

String kalanMetni(Duration kalan, {bool saniyeGoster = true}) {
  if (kalan.isNegative) kalan = Duration.zero;
  final saat = kalan.inHours;
  final dakika = kalan.inMinutes % 60;
  if (!saniyeGoster) {
    return '${ikiHane(saat)}:${ikiHane(dakika)}';
  }
  final saniye = kalan.inSeconds % 60;
  if (saat > 0) {
    return '${ikiHane(saat)}:${ikiHane(dakika)}:${ikiHane(saniye)}';
  }
  return '${ikiHane(dakika)}:${ikiHane(saniye)}';
}
