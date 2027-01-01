import 'package:flutter/material.dart';

import '../../clock_service.dart';
import '../../languages.dart';
import '../../sonraki_vakit.dart';
import '../../theme/app_theme.dart';
import 'prayer_display.dart';

class PrayerTimesStrip extends StatefulWidget {
  final Map<String, dynamic> vakitler;

  const PrayerTimesStrip({super.key, required this.vakitler});

  @override
  State<PrayerTimesStrip> createState() => _PrayerTimesStripState();
}

class _PrayerTimesStripState extends State<PrayerTimesStrip> {
  SonrakiVakit? _sonraki;

  int? _sonDakika;

  @override
  void initState() {
    super.initState();
    _guncelle();
    ClockService.instance.dakika.addListener(_guncelle);
  }

  @override
  void didUpdateWidget(covariant PrayerTimesStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.vakitler, widget.vakitler)) {
      _sonDakika = null;
      _guncelle();
    }
  }

  @override
  void dispose() {
    ClockService.instance.dakika.removeListener(_guncelle);
    super.dispose();
  }

  void _guncelle() {
    if (widget.vakitler.isEmpty || !mounted) return;
    final simdi = sehirDuvarSaati(widget.vakitler);
    final dakika = simdi.hour * 60 + simdi.minute;
    if (dakika == _sonDakika) return;
    _sonDakika = dakika;
    final yeni = sonrakiVakitHesapla(widget.vakitler, simdi);
    if (yeni?.index != _sonraki?.index) {
      setState(() => _sonraki = yeni);
    } else {
      _sonraki = yeni;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.vakitler.isEmpty) return const SizedBox.shrink();

    final cuma = cumaMi(widget.vakitler);
    final textTheme = Theme.of(context).textTheme;
    final children = <Widget>[];

    for (var i = 0; i < vakitAnahtarlari.length; i++) {
      final secili = _sonraki?.index == i;
      children.add(
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                vakitEtiketi(i, cuma: cuma),
                textDirection: metinYonu,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  height: 1.15,
                  fontWeight: secili ? FontWeight.w600 : FontWeight.w500,
                  color: secili ? AppColors.gold : AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  vakitSaat(widget.vakitler, i),
                  textDirection: TextDirection.ltr,
                  maxLines: 1,
                  softWrap: false,
                  style: textTheme.bodySmall?.copyWith(
                    height: 1.15,
                    fontWeight: secili ? FontWeight.w600 : FontWeight.w500,
                    color:
                        secili ? AppColors.goldBright : AppColors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: children),
    );
  }
}
