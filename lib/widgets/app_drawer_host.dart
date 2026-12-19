import 'dart:math' as math;

import 'package:flutter/material.dart';

class AppDrawerHost extends StatefulWidget {
  final Widget child;

  final Widget drawer;

  final Widget? endDrawer;

  final Color scrimColor;

  final double maxWidth;

  const AppDrawerHost({
    super.key,
    required this.child,
    required this.drawer,
    this.endDrawer,
    this.scrimColor = Colors.black,
    this.maxWidth = 380,
  });

  @override
  State<AppDrawerHost> createState() => AppDrawerHostState();
}

class AppDrawerHostState extends State<AppDrawerHost>
    with TickerProviderStateMixin {
  static const Duration _animasyonSuresi = Duration(milliseconds: 260);
  static const double _kenarAlanGenisligi = 22;
  static const double _hizEsigi = 320;

  late final AnimationController _bas;
  late final AnimationController _bit;
  late final Listenable _birlesik;

  bool _monteEdildi = false;

  @override
  void initState() {
    super.initState();
    _bas = AnimationController(vsync: this, duration: _animasyonSuresi)
      ..addStatusListener(_durumDegisti);
    _bit = AnimationController(vsync: this, duration: _animasyonSuresi)
      ..addStatusListener(_durumDegisti);
    _birlesik = Listenable.merge([_bas, _bit]);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _monteEdildi = true);
    });
  }

  @override
  void dispose() {
    _bas.dispose();
    _bit.dispose();
    super.dispose();
  }

  void _durumDegisti(AnimationStatus _) {
    if (mounted) setState(() {});
  }

  bool get _kapali => _bas.isDismissed && _bit.isDismissed;

  void openDrawer() {
    if (!_bit.isDismissed) _bit.value = 0;
    _bas.forward();
  }

  void closeDrawer() => _bas.reverse();

  void openEndDrawer() {
    if (!_bas.isDismissed) _bas.value = 0;
    _bit.forward();
  }

  void closeEndDrawer() => _bit.reverse();

  void closeAll() {
    _bas.value = 0;
    _bit.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    final genislik = math.min(
      MediaQuery.sizeOf(context).width * 0.86,
      widget.maxWidth,
    );
    final sistemKenar = MediaQuery.systemGestureInsetsOf(context);
    final solSistemKenar = math.max(0.0, sistemKenar.left);
    final sagSistemKenar = math.max(0.0, sistemKenar.right);
    final kapali = _kapali;

    return PopScope(
      canPop: kapali,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (!_bit.isDismissed) {
          closeEndDrawer();
        } else {
          closeDrawer();
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            ignoring: !kapali,
            child: ExcludeSemantics(
              excluding: !kapali,
              child: widget.child,
            ),
          ),
          _kenarAlani(
            sag: false,
            genislik: genislik,
            sistemKenar: solSistemKenar,
          ),
          if (widget.endDrawer != null)
            _kenarAlani(
              sag: true,
              genislik: genislik,
              sistemKenar: sagSistemKenar,
            ),
          _perde(kapali),
          if (_monteEdildi)
            _panel(
              kontrol: _bas,
              sag: false,
              genislik: genislik,
              child: widget.drawer,
            ),
          if (_monteEdildi && widget.endDrawer != null)
            _panel(
              kontrol: _bit,
              sag: true,
              genislik: genislik,
              child: widget.endDrawer!,
            ),
        ],
      ),
    );
  }

  Widget _perde(bool kapali) {
    return Positioned.fill(
      child: Offstage(
        offstage: kapali,
        child: IgnorePointer(
          ignoring: kapali,
          child: AnimatedBuilder(
            animation: _birlesik,
            builder: (context, _) {
              final deger = math.max(_bas.value, _bit.value);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: closeAll,
                child: ColoredBox(
                  color: widget.scrimColor.withAlpha((deger * 122).round()),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _panel({
    required AnimationController kontrol,
    required bool sag,
    required double genislik,
    required Widget child,
  }) {
    final baslangicX = sag ? 1.0 : -1.0;

    return Positioned(
      top: 0,
      bottom: 0,
      left: sag ? null : 0,
      right: sag ? 0 : null,
      width: genislik,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: kontrol,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (_) => kontrol.stop(),
            onHorizontalDragUpdate: (d) => _surukle(
              kontrol: kontrol,
              dx: d.delta.dx,
              sag: sag,
              genislik: genislik,
            ),
            onHorizontalDragEnd: (d) => _surukleBitti(
              kontrol: kontrol,
              hiz: d.velocity.pixelsPerSecond.dx,
              sag: sag,
            ),
            onHorizontalDragCancel: () => _surukleBitti(
              kontrol: kontrol,
              hiz: 0,
              sag: sag,
            ),
            child: child,
          ),
          builder: (context, panel) {
            return Offstage(
              offstage: kontrol.isDismissed,
              child: IgnorePointer(
                ignoring: kontrol.status == AnimationStatus.reverse ||
                    kontrol.isDismissed,
                child: FractionalTranslation(
                  translation: Offset(
                    baslangicX *
                        (1 - Curves.easeOutCubic.transform(kontrol.value)),
                    0,
                  ),
                  child: panel,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _kenarAlani({
    required bool sag,
    required double genislik,
    required double sistemKenar,
  }) {
    final kontrol = sag ? _bit : _bas;
    return Positioned(
      top: 0,
      bottom: 0,
      left: sag ? null : sistemKenar,
      right: sag ? sistemKenar : null,
      width: _kenarAlanGenisligi,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragStart: (_) => kontrol.stop(),
        onHorizontalDragUpdate: (d) => _surukle(
          kontrol: kontrol,
          dx: d.delta.dx,
          sag: sag,
          genislik: genislik,
        ),
        onHorizontalDragEnd: (d) => _surukleBitti(
          kontrol: kontrol,
          hiz: d.velocity.pixelsPerSecond.dx,
          sag: sag,
        ),
        onHorizontalDragCancel: () => _surukleBitti(
          kontrol: kontrol,
          hiz: 0,
          sag: sag,
        ),
      ),
    );
  }

  void _surukle({
    required AnimationController kontrol,
    required double dx,
    required bool sag,
    required double genislik,
  }) {
    if (genislik <= 0) return;
    if (sag ? !_bas.isDismissed : !_bit.isDismissed) return;
    final yon = sag ? -1.0 : 1.0;
    final yeni = kontrol.value + (dx / genislik) * yon;
    kontrol.value = math.min(1.0, math.max(0.0, yeni));
  }

  void _surukleBitti({
    required AnimationController kontrol,
    required double hiz,
    required bool sag,
  }) {
    if (sag ? !_bas.isDismissed : !_bit.isDismissed) return;
    final acilmaYonu = sag ? -1.0 : 1.0;
    final etkinHiz = hiz * acilmaYonu;
    if (etkinHiz.abs() >= _hizEsigi) {
      if (etkinHiz > 0) {
        kontrol.forward();
      } else {
        kontrol.reverse();
      }
      return;
    }
    if (kontrol.value >= 0.5) {
      kontrol.forward();
    } else {
      kontrol.reverse();
    }
  }
}
