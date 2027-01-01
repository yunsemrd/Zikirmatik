import 'package:flutter/material.dart';

import '../../cities.dart';
import '../../languages.dart';
import '../../theme/app_theme.dart';

class HomeHeader extends StatefulWidget {
  final String sehir;
  final DateTime? referansTarih;
  final VoidCallback onMenu;
  final VoidCallback onCityTap;

  const HomeHeader({
    super.key,
    required this.sehir,
    this.referansTarih,
    required this.onMenu,
    required this.onCityTap,
  });

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  (String, String, int, int, int)? _sonTarihAnahtari;
  String? _sonTarihMetni;

  String _tarih(BuildContext context) {
    final ham = widget.referansTarih ?? DateTime.now();
    final localeEtiketi =
        Localizations.maybeLocaleOf(context)?.toLanguageTag() ?? '';
    final anahtar = (
      localeEtiketi,
      LanguageManager.current,
      ham.year,
      ham.month,
      ham.day,
    );
    if (_sonTarihAnahtari == anahtar && _sonTarihMetni != null) {
      return _sonTarihMetni!;
    }
    final localizations = MaterialLocalizations.of(context);
    final takvimGunu = DateTime(ham.year, ham.month, ham.day);
    final metin = batiRakamlari(localizations.formatFullDate(takvimGunu));
    _sonTarihAnahtari = anahtar;
    _sonTarihMetni = metin;
    return metin;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Tooltip(
            message: ceviri('menu'),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: const Key('home_menu_buton'),
                onTap: widget.onMenu,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                splashColor: AppColors.gold.withAlpha(14),
                highlightColor: Colors.transparent,
                child: const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    Icons.menu_rounded,
                    size: 22,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: InkWell(
              onTap: widget.onCityTap,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              splashColor: AppColors.gold.withAlpha(12),
              highlightColor: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xs,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            sehirAdiGoster(widget.sehir),
                            textDirection: metinYonu,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.expand_more_rounded,
                          size: 15,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _tarih(context),
                      textDirection: metinYonu,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
