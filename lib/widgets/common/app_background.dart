import 'dart:async';

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
  final bool showKaaba;

  static const ImageProvider _kabeGorsel = ResizeImage(
    AssetImage('assets/kabe.jpg'),
    width: 320,
  );
  static bool _onbelleklendi = false;

  static void onbellekle(BuildContext context) {
    if (_onbelleklendi) return;
    _onbelleklendi = true;
    unawaited(
      precacheImage(_kabeGorsel, context).catchError((Object _) {
        _onbelleklendi = false;
      }),
    );
  }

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
            child: Image(
              image: _kabeGorsel,
              fit: BoxFit.cover,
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
