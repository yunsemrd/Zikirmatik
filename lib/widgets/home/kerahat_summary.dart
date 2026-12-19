import 'package:flutter/material.dart';

import '../../clock_service.dart';
import '../../kerahat_service.dart';
import '../../languages.dart';
import '../../saat_format.dart';
import '../../sonraki_vakit.dart';
import '../../theme/app_theme.dart';

class KerahatSummary extends StatefulWidget {
  final KerahatVakitleri kerahat;
  final Map<String, dynamic> vakitler;

  const KerahatSummary({
    super.key,
    required this.kerahat,
    required this.vakitler,
  });

  @override
  State<KerahatSummary> createState() => _KerahatSummaryState();
}

class _KerahatSummaryState extends State<KerahatSummary> {
  int? _sonDakika;
  int? _gunesDk;
  int? _sabahBitisDk;
  int? _ogleBasDk;
  int? _ogleDk;
  int? _aksamBasDk;
  int? _aksamDk;
  bool _sabahAktif = false;
  bool _ogleAktif = false;
  bool _aksamAktif = false;

  @override
  void initState() {
    super.initState();
    _sinirlariHesapla();
    ClockService.instance.dakika.addListener(_tik);
  }

  @override
  void dispose() {
    ClockService.instance.dakika.removeListener(_tik);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant KerahatSummary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.vakitler, widget.vakitler) ||
        oldWidget.kerahat != widget.kerahat) {
      _sinirlariHesapla();
    }
  }

  void _sinirlariHesapla() {
    final gunes = hamVakitSaati(widget.vakitler, 'Sunrise', 'gunes');
    final ogle = hamVakitSaati(widget.vakitler, 'Dhuhr', 'ogle');
    final aksam = hamVakitSaati(widget.vakitler, 'Maghrib', 'aksam');
    _gunesDk = dakikaDegeri(gunes);
    _sabahBitisDk = dakikaDegeri(widget.kerahat.sabahBitis);
    _ogleBasDk = dakikaDegeri(widget.kerahat.ogleBaslangic);
    _ogleDk = dakikaDegeri(ogle);
    _aksamBasDk = dakikaDegeri(widget.kerahat.aksamBaslangic);
    _aksamDk = dakikaDegeri(aksam);
    final simdiDk = _simdiDakika();
    _sonDakika = simdiDk;
    _sabahAktif = _aktifMi(_gunesDk, _sabahBitisDk, simdiDk);
    _ogleAktif = _aktifMi(_ogleBasDk, _ogleDk, simdiDk);
    _aksamAktif = _aktifMi(_aksamBasDk, _aksamDk, simdiDk);
  }

  int? _simdiDakika() {
    if (widget.vakitler.isEmpty) return null;
    final simdi = sehirDuvarSaati(widget.vakitler);
    return simdi.hour * 60 + simdi.minute;
  }

  void _tik() {
    final dakika = _simdiDakika();
    if (!mounted || dakika == _sonDakika) return;
    _sonDakika = dakika;
    final sabah = _aktifMi(_gunesDk, _sabahBitisDk, dakika);
    final ogle = _aktifMi(_ogleBasDk, _ogleDk, dakika);
    final aksam = _aktifMi(_aksamBasDk, _aksamDk, dakika);
    if (sabah != _sabahAktif || ogle != _ogleAktif || aksam != _aksamAktif) {
      setState(() {
        _sabahAktif = sabah;
        _ogleAktif = ogle;
        _aksamAktif = aksam;
      });
    }
  }

  bool _aktifMi(int? baslangic, int? bitis, int? simdiDakika) {
    if (baslangic == null || bitis == null || simdiDakika == null) {
      return false;
    }
    return baslangic <= bitis
        ? (simdiDakika >= baslangic && simdiDakika < bitis)
        : (simdiDakika >= baslangic || simdiDakika < bitis);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.kerahat.bosMu) return const SizedBox.shrink();

    return ValueListenableBuilder<String>(
      valueListenable: LanguageManager.activeLanguage,
      builder: (context, _, _) {
        final gunes = hamVakitSaati(widget.vakitler, 'Sunrise', 'gunes');
        final ogle = hamVakitSaati(widget.vakitler, 'Dhuhr', 'ogle');
        final aksam = hamVakitSaati(widget.vakitler, 'Maghrib', 'aksam');

        final satirlar = [
          (
            label: ceviri('kerahat_sabah'),
            aralik:
                '${saatGoster(gunes)} – ${saatGoster(widget.kerahat.sabahBitis)}',
            aktif: _sabahAktif,
          ),
          (
            label: ceviri('kerahat_ogle'),
            aralik:
                '${saatGoster(widget.kerahat.ogleBaslangic)} – ${saatGoster(ogle)}',
            aktif: _ogleAktif,
          ),
          (
            label: ceviri('kerahat_aksam'),
            aralik:
                '${saatGoster(widget.kerahat.aksamBaslangic)} – ${saatGoster(aksam)}',
            aktif: _aksamAktif,
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ceviri('kerahat_baslik'),
              textDirection: metinYonu,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 13,
                  ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < satirlar.length; i++) ...[
              if (i > 0) const SizedBox(height: 5),
              _satir(context, satirlar[i].label, satirlar[i].aralik,
                  satirlar[i].aktif),
            ],
          ],
        );
      },
    );
  }

  Widget _satir(
    BuildContext context,
    String label,
    String aralik,
    bool aktif,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            textDirection: metinYonu,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                  fontWeight: aktif ? FontWeight.w600 : FontWeight.w400,
                  color:
                      aktif ? AppColors.textPrimary : AppColors.textSecondary,
                ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          aralik,
          textDirection: TextDirection.ltr,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 12.5,
            fontWeight: aktif ? FontWeight.w600 : FontWeight.w400,
            color: aktif ? AppColors.gold : AppColors.textMuted,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
