import 'dart:async';

import 'package:flutter/widgets.dart';

class ClockService with WidgetsBindingObserver {
  ClockService._();

  static final ClockService instance = ClockService._();

  late final _SaatNotifier _simdi = _SaatNotifier(DateTime.now());
  late final _SaatNotifier _dakika = _SaatNotifier(DateTime.now());

  ValueNotifier<DateTime> get simdi => _simdi;

  ValueNotifier<DateTime> get dakika => _dakika;

  Timer? _timer;
  bool _saniyeModu = false;
  bool _duraklatildi = false;
  bool _gozlemciKayitli = false;

  void _dinleyiciEklendi() {
    if (!_gozlemciKayitli) {
      WidgetsBinding.instance.addObserver(this);
      _gozlemciKayitli = true;
    }
    final durum = WidgetsBinding.instance.lifecycleState;
    if (durum != null) {
      _duraklatildi = durum != AppLifecycleState.resumed;
    }
    _zamanlayiciyiGuncelle();
  }

  void _dinleyiciCikarildi() {
    _zamanlayiciyiGuncelle();
    if (_gozlemciKayitli && !_simdi.dinleniyor && !_dakika.dinleniyor) {
      WidgetsBinding.instance.removeObserver(this);
      _gozlemciKayitli = false;
      _duraklatildi = false;
    }
  }

  bool _dakikaDegisti(DateTime an, DateTime onceki) {
    return an.year != onceki.year ||
        an.month != onceki.month ||
        an.day != onceki.day ||
        an.hour != onceki.hour ||
        an.minute != onceki.minute;
  }

  void _zamanlayiciyiGuncelle() {
    if (_duraklatildi || (!_simdi.dinleniyor && !_dakika.dinleniyor)) {
      _durdur();
      return;
    }

    if (_simdi.dinleniyor) {
      if (_timer != null && _saniyeModu) return;
      _durdur();
      _saniyeModu = true;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        final an = DateTime.now();
        _simdi.value = an;
        if (_dakikaDegisti(an, _dakika.value)) {
          _dakika.value = an;
        }
      });
    } else {
      if (_timer != null && !_saniyeModu) return;
      _durdur();
      _saniyeModu = false;
      _dakikaZamanlayicisiKur();
    }
  }

  void _dakikaZamanlayicisiKur() {
    if (_duraklatildi || _simdi.dinleniyor || !_dakika.dinleniyor) {
      return;
    }
    final an = DateTime.now();
    final int kalanSaniye = (60 - an.second).clamp(1, 60);
    _timer = Timer(Duration(seconds: kalanSaniye), () {
      _timer = null;
      if (_duraklatildi || _simdi.dinleniyor || !_dakika.dinleniyor) {
        return;
      }
      final guncel = DateTime.now();
      if (_dakikaDegisti(guncel, _dakika.value)) {
        _dakika.value = guncel;
      }
      _dakikaZamanlayicisiKur();
    });
  }

  void _durdur() {
    _timer?.cancel();
    _timer = null;
    _saniyeModu = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _duraklatildi = false;
      final an = DateTime.now();
      _simdi.value = an;
      _dakika.value = an;
      _zamanlayiciyiGuncelle();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _duraklatildi = true;
      _durdur();
    }
  }
}

class _SaatNotifier extends ValueNotifier<DateTime> {
  _SaatNotifier(super.value);

  bool get dinleniyor => hasListeners;

  @override
  DateTime get value => hasListeners ? super.value : DateTime.now();

  @override
  void addListener(VoidCallback listener) {
    final ilkDinleyici = !hasListeners;
    if (ilkDinleyici) {
      value = DateTime.now();
    }
    super.addListener(listener);
    if (ilkDinleyici) ClockService.instance._dinleyiciEklendi();
  }

  @override
  void removeListener(VoidCallback listener) {
    final vardi = hasListeners;
    super.removeListener(listener);
    if (vardi && !hasListeners) ClockService.instance._dinleyiciCikarildi();
  }
}
