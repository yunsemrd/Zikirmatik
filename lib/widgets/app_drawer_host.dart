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

class _MaksimumAnimasyon extends Animation<double> {
  final Animation<double> ilk;
  final Animation<double> ikinci;
  final Listenable _birlesik;

  _MaksimumAnimasyon({
    required this.ilk,
    required this.ikinci,
    required Listenable birlesik,
  }) : _birlesik = birlesik;

  @override
  void addListener(VoidCallback listener) => _birlesik.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _birlesik.removeListener(listener);

  @override
  void addStatusListener(AnimationStatusListener listener) {
    ilk.addStatusListener(listener);
    ikinci.addStatusListener(listener);
  }

  @override
  void removeStatusListener(AnimationStatusListener listener) {
    ilk.removeStatusListener(listener);
    ikinci.removeStatusListener(listener);
  }

  @override
  AnimationStatus get status => ilk.isDismissed ? ikinci.status : ilk.status;

  @override
  double get value => math.max(ilk.value, ikinci.value);
}

class AppDrawerHostState extends State<AppDrawerHost>
    with TickerProviderStateMixin {
  static const Duration _animasyonSuresi = Duration(milliseconds: 260);
  static const double _kenarAlanGenisligi = 22;
  static const double _hizEsigi = 320;

  late final AnimationController _bas;
  late final AnimationController _bit;
  late final CurvedAnimation _basEgri;
  late final CurvedAnimation _bitEgri;
  late final Animation<Offset> _basSolKaydirma;
  late final Animation<Offset> _basSagKaydirma;
  late final Animation<Offset> _bitSolKaydirma;
  late final Animation<Offset> _bitSagKaydirma;
  late final Listenable _birlesik;
  late final _MaksimumAnimasyon _perdeAnimasyonu;

  bool _monteEdildi = false;

  @override
  void initState() {
    super.initState();
    _bas = AnimationController(vsync: this, duration: _animasyonSuresi)
      ..addStatusListener(_durumDegisti);
    _bit = AnimationController(vsync: this, duration: _animasyonSuresi)
      ..addStatusListener(_durumDegisti);
    _basEgri = CurvedAnimation(parent: _bas, curve: Curves.easeOutCubic);
    _bitEgri = CurvedAnimation(parent: _bit, curve: Curves.easeOutCubic);
    final solTween = Tween<Offset>(
      begin: const Offset(-1, 0),
      end: Offset.zero,
    );
    final sagTween = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    );
    _basSolKaydirma = solTween.animate(_basEgri);
    _basSagKaydirma = sagTween.animate(_basEgri);
    _bitSolKaydirma = solTween.animate(_bitEgri);
    _bitSagKaydirma = sagTween.animate(_bitEgri);
    _birlesik = Listenable.merge([_bas, _bit]);
    _perdeAnimasyonu = _MaksimumAnimasyon(
      ilk: _bas,
      ikinci: _bit,
      birlesik: _birlesik,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _monteEdildi = true);
    });
  }

  @override
  void dispose() {
    _basEgri.dispose();
    _bitEgri.dispose();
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
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final basSag = rtl;
    final bitSag = !rtl;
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
            kontrol: _bas,
            sag: basSag,
            genislik: genislik,
            sistemKenar: basSag ? sagSistemKenar : solSistemKenar,
          ),
          if (widget.endDrawer != null)
            _kenarAlani(
              kontrol: _bit,
              sag: bitSag,
              genislik: genislik,
              sistemKenar: bitSag ? sagSistemKenar : solSistemKenar,
            ),
          _perde(kapali),
          if (_monteEdildi)
            _panel(
              kontrol: _bas,
              kaydirma: basSag ? _basSagKaydirma : _basSolKaydirma,
              sag: basSag,
              genislik: genislik,
              child: widget.drawer,
            ),
          if (_monteEdildi && widget.endDrawer != null)
            _panel(
              kontrol: _bit,
              kaydirma: bitSag ? _bitSagKaydirma : _bitSolKaydirma,
              sag: bitSag,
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
          child: FadeTransition(
            opacity: _perdeAnimasyonu,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: closeAll,
              child: ColoredBox(
                color: widget.scrimColor.withAlpha(122),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _panel({
    required AnimationController kontrol,
    required Animation<Offset> kaydirma,
    required bool sag,
    required double genislik,
    required Widget child,
  }) {
    final kapali = kontrol.isDismissed;
    final etkilemez = kontrol.status == AnimationStatus.reverse || kapali;

    return Positioned(
      top: 0,
      bottom: 0,
      left: sag ? null : 0,
      right: sag ? 0 : null,
      width: genislik,
      child: RepaintBoundary(
        child: Offstage(
          offstage: kapali,
          child: IgnorePointer(
            ignoring: etkilemez,
            child: SlideTransition(
              position: kaydirma,
              textDirection: TextDirection.ltr,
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
            ),
          ),
        ),
      ),
    );
  }

  Widget _kenarAlani({
    required AnimationController kontrol,
    required bool sag,
    required double genislik,
    required double sistemKenar,
  }) {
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
    final diger = identical(kontrol, _bas) ? _bit : _bas;
    if (!diger.isDismissed) return;
    final onceKapali = kontrol.isDismissed;
    final yon = sag ? -1.0 : 1.0;
    final yeni = kontrol.value + (dx / genislik) * yon;
    kontrol.value = math.min(1.0, math.max(0.0, yeni));
    if (onceKapali != kontrol.isDismissed && mounted) {
      setState(() {});
    }
  }

  void _surukleBitti({
    required AnimationController kontrol,
    required double hiz,
    required bool sag,
  }) {
    final diger = identical(kontrol, _bas) ? _bit : _bas;
    if (!diger.isDismissed) return;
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
