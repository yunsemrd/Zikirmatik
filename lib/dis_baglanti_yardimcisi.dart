import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'baglanti_hata_mesaji.dart';
import 'languages.dart';

Future<void> disBaglantiAc(
  BuildContext context,
  String rawUrl, {
  Future<void> Function(Uri uri)? urlAcici,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  var acildi = false;
  try {
    final uri = Uri.parse(rawUrl);
    if (urlAcici != null) {
      await urlAcici(uri);
      acildi = true;
    } else if (await canLaunchUrl(uri)) {
      acildi = await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  } catch (e) {
    debugPrint('Bağlantı açma hatası: $e');
  }
  if (!acildi && messenger != null && messenger.mounted) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          baglantiAcilamadiMesaji(),
          textDirection: metinYonu,
        ),
      ),
    );
  }
}
