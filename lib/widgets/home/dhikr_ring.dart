import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../languages.dart';
import '../../theme/app_theme.dart';

class DhikrRing extends StatefulWidget {
  final String zikir;
  final int counter;
  final ValueListenable<int>? counterListenable;

  final double maxBoyut;
  final VoidCallback onTap;
  final VoidCallback onReset;
  final VoidCallback onChange;

  const DhikrRing({
    super.key,
    required this.zikir,
    this.counter = 0,
    this.counterListenable,
    required this.onTap,
    required this.onReset,
    required this.onChange,
    this.maxBoyut = 340,
  });

  @override
  State<DhikrRing> createState() => _DhikrRingState();
}

class _DhikrRingState extends State<DhikrRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.955)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.955, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 55,
      ),
    ]).animate(_bounce);
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _tap() {
    _bounce.forward(from: 0);
    widget.onTap();
  }

  String _zikirBasligi() => zikirAdiCevir(widget.zikir);

  Widget _sayaclaOlustur(
    Widget Function(BuildContext context, int sayac, Widget? child) builder, {
    Widget? child,
  }) {
    final dinleyici = widget.counterListenable;
    if (dinleyici == null) {
      return builder(context, widget.counter, child);
    }
    return ValueListenableBuilder<int>(
      valueListenable: dinleyici,
      builder: builder,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final butonStili = TextButton.styleFrom(
      foregroundColor: AppColors.textSecondary,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      minimumSize: const Size(48, 48),
      tapTargetSize: MaterialTapTargetSize.padded,
      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final genislikSiniri = constraints.maxWidth - 8;
        const altSatirPayi = 88.0;
        final yukseklikSiniri = constraints.hasBoundedHeight
            ? constraints.maxHeight - altSatirPayi
            : double.infinity;
        final minHalka = constraints.hasBoundedHeight
            ? math.min(140.0, math.max(88.0, yukseklikSiniri))
            : 140.0;
        final size = math.min(
          widget.maxBoyut,
          math.max(
            minHalka,
            math.min(genislikSiniri, yukseklikSiniri),
          ),
        );
        final icerik = SizedBox(
          width: constraints.hasBoundedWidth ? constraints.maxWidth : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                child: Text(
                  _zikirBasligi(),
                  textDirection: metinYonu,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              _sayaclaOlustur(
                (context, sayac, child) => Semantics(
                  button: true,
                  excludeSemantics: true,
                  label: ceviri('zikir_arttir'),
                  value: '$sayac',
                  hint: ceviri('zikir_arttir_ipucu'),
                  child: child,
                ),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _tap,
                  child: ScaleTransition(
                    scale: _scale,
                    child: SizedBox(
                      width: size,
                      height: size,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.surface,
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: RepaintBoundary(
                              child: _sayaclaOlustur(
                                (context, sayac, _) => CustomPaint(
                                  painter: _RingPainter(
                                    accentColor: AppColors.gold,
                                    progress: sayac <= 0
                                        ? 0.0
                                        : (sayac % 33 == 0
                                            ? 1.0
                                            : (sayac % 33) / 33.0),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: Padding(
                              padding: EdgeInsets.all(size * 0.13),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _sayaclaOlustur(
                                      (context, sayac, _) => Text(
                                        '$sayac',
                                        textDirection: TextDirection.ltr,
                                        maxLines: 1,
                                        style: Theme.of(context)
                                            .textTheme
                                            .displayLarge
                                            ?.copyWith(
                                          fontSize: 62,
                                          height: 1,
                                          color: AppColors.textPrimary,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Icon(
                                      Icons.add_rounded,
                                      color: AppColors.textMuted
                                          .withValues(alpha: 0.8),
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.md,
                runSpacing: 2,
                children: [
                  TextButton.icon(
                    onPressed: widget.onReset,
                    style: butonStili,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: Text(
                      ceviri('sifirla'),
                      textDirection: metinYonu,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: widget.onChange,
                    style: butonStili,
                    icon: const Icon(Icons.sync_rounded, size: 16),
                    label: Text(
                      ceviri('degistir'),
                      textDirection: metinYonu,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
        if (constraints.hasBoundedHeight) {
          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: icerik,
          );
        }
        return icerik;
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final Color accentColor;
  final double progress;

  static final Paint _trackPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.5;

  static final Paint _progressPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.5
    ..strokeCap = StrokeCap.round;

  const _RingPainter({
    required this.accentColor,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ringRadius = size.width / 2 - 4;

    _trackPaint.color = AppColors.borderStrong;
    canvas.drawCircle(center, ringRadius, _trackPaint);

    if (progress > 0) {
      _progressPaint.color = accentColor;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: ringRadius),
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        _progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.accentColor != accentColor ||
        oldDelegate.progress != progress;
  }
}
