import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'apk_kurucu.dart';
import 'guncelleme_metinleri.dart';
import 'guncelleme_servisi.dart';
import 'languages.dart';
import 'theme/app_theme.dart';

class GuncellemeDiyalogu extends StatefulWidget {
  const GuncellemeDiyalogu({
    super.key,
    required this.guncelleme,
    this.geciciKlasor,
    this.indirmeOlustur,
    this.kurucu,
  });

  final GuncellemeBilgisi guncelleme;
  final Future<Directory> Function()? geciciKlasor;
  final IndirmeGorevi Function(File hedefDosya)? indirmeOlustur;
  final Future<bool> Function(File dosya)? kurucu;

  static Future<void> ac(BuildContext context, GuncellemeBilgisi guncelleme) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => GuncellemeDiyalogu(guncelleme: guncelleme),
    );
  }

  @override
  State<GuncellemeDiyalogu> createState() => _GuncellemeDiyaloguState();
}

class _GuncellemeDiyaloguState extends State<GuncellemeDiyalogu> {
  double _ilerleme = 0;
  IndirmeGorevi? _indirme;
  bool _iptalIstendi = false;
  bool _kapandi = false;

  @override
  void initState() {
    super.initState();
    unawaited(_indirmeyiBaslat());
  }

  Future<void> _indirmeyiBaslat() async {
    try {
      final klasor = await (widget.geciciKlasor ?? getTemporaryDirectory)();
      if (!mounted || _iptalIstendi) return;

      final dosya = File(
        '${klasor.path}${Platform.pathSeparator}'
        '${GuncellemeServisi.guncellemeDosyaAdi}',
      );

      final gorev =
          widget.indirmeOlustur?.call(dosya) ??
          GuncellemeIndirme(url: widget.guncelleme.apkUrl, hedefDosya: dosya);
      _indirme = gorev;

      if (_iptalIstendi) {
        await gorev.iptalEt();
        return;
      }

      await gorev.basla(
        ilerleme: (deger) {
          if (!mounted || _kapandi) return;
          setState(() => _ilerleme = deger);
        },
      );

      if (!mounted || _kapandi) return;
      _kapandi = true;
      setState(() => _ilerleme = 1);

      final messenger = ScaffoldMessenger.maybeOf(context);
      final navigator = Navigator.of(context);
      final hataMetni = ceviri('hata');
      final yon = metinYonu;
      if (navigator.canPop()) navigator.pop();

      try {
        await (widget.kurucu ?? ApkKurucu.kur)(dosya);
      } catch (_) {
        messenger?.showSnackBar(
          SnackBar(content: Text(hataMetni, textDirection: yon)),
        );
      }
    } on GuncellemeIptal {
      return;
    } catch (_) {
      if (!mounted || _kapandi) return;
      _kapandi = true;

      final messenger = ScaffoldMessenger.maybeOf(context);
      final navigator = Navigator.of(context);
      if (navigator.canPop()) navigator.pop();
      messenger?.showSnackBar(
        SnackBar(content: Text(ceviri('hata'), textDirection: metinYonu)),
      );
    }
  }

  Future<void> _iptalEt() async {
    if (_kapandi) return;
    _kapandi = true;
    _iptalIstendi = true;

    await _indirme?.iptalEt();

    if (mounted) {
      final navigator = Navigator.of(context);
      if (navigator.canPop()) navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dil = LanguageManager.current;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _iptalEt();
      },
      child: AlertDialog(
        title: Text(
          GuncellemeMetinleri.ceviri(dil, 'guncelleme_indiriliyor'),
          textDirection: metinYonu,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _ilerleme,
                minHeight: 7,
                backgroundColor: AppColors.border,
                color: AppColors.gold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '%${(_ilerleme * 100).round()}',
              key: const Key('guncelleme_yuzde'),
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            key: const Key('guncelleme_iptal_buton'),
            onPressed: _iptalEt,
            child: Text(
              GuncellemeMetinleri.ceviri(dil, 'iptal'),
              textDirection: metinYonu,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
