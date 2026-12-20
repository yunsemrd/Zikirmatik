import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'kamu_spotu_en.dart';
import 'kamu_spotu_model.dart';

TextDirection _kamuSpotuYon(String dil) {
  if (dil == 'ar' || dil == 'fa' || dil == 'ur') {
    return TextDirection.rtl;
  }
  return TextDirection.ltr;
}

String _sakinBaslik(String metin, String dil) {
  if (metin.isEmpty ||
      metin != metin.toUpperCase() ||
      metin == metin.toLowerCase()) {
    return metin;
  }
  final turkce = dil == 'tr' || dil == 'az';
  final kucuk = turkce
      ? metin.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase()
      : metin.toLowerCase();
  return kucuk.split(' ').map((kelime) {
    if (kelime.isEmpty) return kelime;
    final runes = kelime.runes.toList();
    final ilk = String.fromCharCode(runes.first);
    final kalan = String.fromCharCodes(runes.skip(1));
    final buyukIlk = turkce && ilk == 'i'
        ? 'İ'
        : (turkce && ilk == 'ı' ? 'I' : ilk.toUpperCase());
    return '$buyukIlk$kalan';
  }).join(' ');
}

class KamuSpotuGununSpotuKarti extends StatelessWidget {
  final KamuSpotu spot;
  final String dil;
  final VoidCallback onDetay;
  final VoidCallback onSonraki;
  final VoidCallback onPaylas;
  final bool kayitliMi;
  final VoidCallback? onKaydet;

  const KamuSpotuGununSpotuKarti({
    super.key,
    required this.spot,
    required this.dil,
    required this.onDetay,
    required this.onSonraki,
    required this.onPaylas,
    this.kayitliMi = false,
    this.onKaydet,
  });

  @override
  Widget build(BuildContext context) {
    final yon = _kamuSpotuYon(dil);
    final temaMetin = Theme.of(context).textTheme;

    return RepaintBoundary(
      child: Directionality(
        textDirection: yon,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text(
                      _sakinBaslik(kamuSpotuUiMetni('gunun_spotu', dil), dil),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 2,
                      runSpacing: 2,
                      children: [
                        if (onKaydet != null)
                          Tooltip(
                            message: kamuSpotuUiMetni(
                              kayitliMi ? 'kaydedildi' : 'kaydet',
                              dil,
                            ),
                            child: IconButton(
                              onPressed: onKaydet,
                              icon: Icon(
                                kayitliMi
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                size: 17,
                              ),
                              color: kayitliMi
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        Tooltip(
                          message: kamuSpotuUiMetni('paylas_buton', dil),
                          child: IconButton(
                            key: const Key('kamu_spotu_gunun_paylas'),
                            onPressed: onPaylas,
                            icon: const Icon(Icons.share_rounded, size: 17),
                            color: AppColors.textSecondary,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                        TextButton.icon(
                          key: const Key('kamu_spotu_sonraki_buton'),
                          onPressed: onSonraki,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textSecondary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            minimumSize: const Size(0, 32),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                          ),
                          icon: const Icon(
                            Icons.skip_next_rounded,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          label: Text(
                            kamuSpotuUiMetni('sonraki_spot', dil),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onDetay,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kamuSpotuKategoriEtiketi(spot.kategori, dil),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      spot.baslik(dil),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: temaMetin.titleMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      spot.slogan(dil),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: temaMetin.bodySmall?.copyWith(
                        fontSize: 13.5,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: AppSpacing.sm),
              InkWell(
                key: const Key('kamu_spotu_gunun_detay'),
                onTap: onDetay,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 2,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          kamuSpotuUiMetni('detay_gor', dil),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.gold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        yon == TextDirection.rtl
                            ? Icons.arrow_back_rounded
                            : Icons.arrow_forward_rounded,
                        size: 16,
                        color: AppColors.gold,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class KamuSpotuListeKarti extends StatelessWidget {
  final KamuSpotu spot;
  final String dil;
  final VoidCallback onTap;
  final bool kayitliMi;
  final VoidCallback? onKaydet;
  final int? tamamlananAdim;
  final int? toplamAdim;
  final int? temizGun;

  const KamuSpotuListeKarti({
    super.key,
    required this.spot,
    required this.dil,
    required this.onTap,
    this.kayitliMi = false,
    this.onKaydet,
    this.tamamlananAdim,
    this.toplamAdim,
    this.temizGun,
  });

  @override
  Widget build(BuildContext context) {
    final yon = _kamuSpotuYon(dil);
    final temaMetin = Theme.of(context).textTheme;
    final adimGoster = tamamlananAdim != null &&
        toplamAdim != null &&
        tamamlananAdim! > 0 &&
        toplamAdim! > 0;
    final temizGoster = temizGun != null;

    return RepaintBoundary(
      child: Directionality(
        textDirection: yon,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            splashColor: AppColors.gold.withAlpha(12),
            highlightColor: AppColors.surfaceElevated.withAlpha(80),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 2,
                vertical: 14,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      spot.ikon,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          spot.baslik(dil),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: temaMetin.titleMedium?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          spot.slogan(dil),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: temaMetin.bodySmall?.copyWith(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.45,
                          ),
                        ),
                        if (temizGoster || adimGoster) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 12,
                            runSpacing: 4,
                            children: [
                              if (temizGoster)
                                Text(
                                  '$temizGun ${kamuSpotuUiMetni('temiz_gun', dil)}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              if (adimGoster)
                                Text(
                                  '$tamamlananAdim/$toplamAdim ${kamuSpotuUiMetni('uygulanan_adim', dil)}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textMuted,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (onKaydet != null) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      key: Key('kamu_spotu_kaydet_${spot.id}'),
                      tooltip: kamuSpotuUiMetni(
                        kayitliMi ? 'kaydedildi' : 'kaydet',
                        dil,
                      ),
                      onPressed: onKaydet,
                      icon: Icon(
                        kayitliMi
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 18,
                        color:
                            kayitliMi ? AppColors.gold : AppColors.textMuted,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Icon(
                      yon == TextDirection.rtl
                          ? Icons.chevron_left_rounded
                          : Icons.chevron_right_rounded,
                      color: AppColors.textMuted,
                      size: 18,
                    ),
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

class KamuSpotuDetayBaslik extends StatelessWidget {
  final KamuSpotu spot;
  final String dil;

  const KamuSpotuDetayBaslik({
    super.key,
    required this.spot,
    required this.dil,
  });

  @override
  Widget build(BuildContext context) {
    final yon = _kamuSpotuYon(dil);

    return RepaintBoundary(
      child: Directionality(
        textDirection: yon,
        child: Text(
          spot.slogan(dil),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
                height: 1.55,
              ),
        ),
      ),
    );
  }
}
