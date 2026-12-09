import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class AppCard extends StatelessWidget {
  static const BorderRadius _varsayilanYaricap = BorderRadius.all(
    Radius.circular(AppRadius.md),
  );
  static const BoxDecoration _varsayilanSusleme = BoxDecoration(
    color: AppColors.surface,
    borderRadius: _varsayilanYaricap,
    border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
  );

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final Clip clipBehavior;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.margin,
    this.color,
    this.borderRadius,
    this.onTap,
    this.clipBehavior = Clip.hardEdge,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? _varsayilanYaricap;
    final decoration = (color == null && borderRadius == null)
        ? _varsayilanSusleme
        : BoxDecoration(
            color: color ?? AppColors.surface,
            borderRadius: radius,
            border: Border.all(color: AppColors.border),
          );

    if (onTap == null) {
      return Container(
        margin: margin,
        padding: padding,
        decoration: decoration,
        child: child,
      );
    }

    final icerik = Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        splashColor: AppColors.gold.withAlpha(12),
        highlightColor: Colors.transparent,
        child: Padding(padding: padding, child: child),
      ),
    );

    if (clipBehavior == Clip.none && margin == null) {
      return DecoratedBox(decoration: decoration, child: icerik);
    }

    return Container(
      margin: margin,
      clipBehavior: clipBehavior,
      decoration: decoration,
      child: icerik,
    );
  }
}
