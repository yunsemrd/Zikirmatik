import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String favoriEsmalarKey = 'favori_esmalar';

class EsmaFavoriDepolama {
  EsmaFavoriDepolama._();

  static Future<void>? _favoriYazmaSirasi;

  static Future<Set<int>> yukle() async {
    final yuklenen = <int>{};
    try {
      final prefs = await SharedPreferences.getInstance();
      final kayitli = prefs.getStringList(favoriEsmalarKey) ?? const <String>[];
      for (final oge in kayitli) {
        final sira = int.tryParse(oge);
        if (sira != null && sira >= 1 && sira <= 99) {
          yuklenen.add(sira);
        }
      }
    } catch (e) {
      debugPrint('Esma favorileri yüklenemedi: $e');
    }
    return yuklenen;
  }

  static Future<void> kaydet(Iterable<int> favoriler) async {
    final sirali = [
      for (final sira in favoriler.toSet())
        if (sira >= 1 && sira <= 99) sira,
    ]..sort();
    final onceki = _favoriYazmaSirasi;
    final tamamlayici = Completer<void>();
    _favoriYazmaSirasi = tamamlayici.future;
    if (onceki != null) {
      try {
        await onceki;
      } catch (_) {}
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        favoriEsmalarKey,
        sirali.map((e) => e.toString()).toList(),
      );
    } catch (e) {
      debugPrint('Esma favorileri kaydedilemedi: $e');
    } finally {
      if (identical(_favoriYazmaSirasi, tamamlayici.future)) {
        _favoriYazmaSirasi = null;
      }
      if (!tamamlayici.isCompleted) {
        tamamlayici.complete();
      }
    }
  }

  @visibleForTesting
  static void debugReset() {
    _favoriYazmaSirasi = null;
  }
}
