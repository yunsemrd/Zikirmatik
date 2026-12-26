String saatGoster(String ham) => ham.trim();

String dakikaGoster(int dakika) {
  final norm = ((dakika % 1440) + 1440) % 1440;
  final saat = norm ~/ 60;
  final dk = norm % 60;
  return '${saat.toString().padLeft(2, '0')}:'
      '${dk.toString().padLeft(2, '0')}';
}

final RegExp _saatRegex = RegExp(r'^(\d{1,2})\s*:\s*(\d{1,2})(?=$|\s|\(|:)');

({int saat, int dakika})? saatDakikaCoz(dynamic ham) {
  if (ham == null) return null;
  final eslesme = _saatRegex.firstMatch(ham.toString().trim());
  if (eslesme == null) return null;
  final saat = int.tryParse(eslesme.group(1)!);
  final dakika = int.tryParse(eslesme.group(2)!);
  if (saat == null || dakika == null) return null;
  if (saat < 0 || saat > 23 || dakika < 0 || dakika > 59) return null;
  return (saat: saat, dakika: dakika);
}

int? dakikaDegeri(dynamic ham) {
  final cozulmus = saatDakikaCoz(ham);
  if (cozulmus == null) return null;
  return cozulmus.saat * 60 + cozulmus.dakika;
}

String hamVakitSaati(
  Map<String, dynamic> vakitler,
  String anahtar,
  String yedek,
) {
  final birincil = vakitler[anahtar]?.toString().trim() ?? '';
  if (birincil.isNotEmpty) {
    return birincil.split(' ').first;
  }
  final ikincil = vakitler[yedek]?.toString().trim() ?? '';
  if (ikincil.isNotEmpty) {
    return ikincil.split(' ').first;
  }
  return '--:--';
}
