import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
  final bool showKaaba;

  const AppBackground({
    super.key,
    required this.child,
    this.showKaaba = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.background),
        if (showKaaba)
          RepaintBoundary(
            child: Image.asset(
              'assets/kabe.jpg',
              fit: BoxFit.cover,
              cacheWidth: 320,
              filterQuality: FilterQuality.low,
              gaplessPlayback: true,
              opacity: const AlwaysStoppedAnimation<double>(0.07),
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        child,
      ],
    );
  }
}
