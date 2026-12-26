String turkceAsciiCevir(String metin) {
  return metin
      .replaceAll('İ', 'I')
      .replaceAll('ı', 'i')
      .replaceAll('Ş', 'S')
      .replaceAll('ş', 's')
      .replaceAll('Ğ', 'G')
      .replaceAll('ğ', 'g')
      .replaceAll('Ü', 'U')
      .replaceAll('ü', 'u')
      .replaceAll('Ö', 'O')
      .replaceAll('ö', 'o')
      .replaceAll('Ç', 'C')
      .replaceAll('ç', 'c');
}

String buyukAsciiAnahtar(String metin, {bool sapkaliAksanlar = false}) {
  var sonuc = turkceAsciiCevir(metin);
  if (sapkaliAksanlar) {
    sonuc = sonuc
        .replaceAll('Â', 'A')
        .replaceAll('â', 'A')
        .replaceAll('Î', 'I')
        .replaceAll('î', 'I')
        .replaceAll('Û', 'U')
        .replaceAll('û', 'U');
  }
  return sonuc.toUpperCase().trim();
}

String aramaMetniNormalize(
  String metin, {
  bool tatweelSil = true,
  bool kesmeIsaretleriniSil = false,
  bool genisKesmeIsaretleri = false,
  bool urduHehEsle = true,
  bool farscaYehKafEsle = true,
  bool aksanliAEsle = false,
  bool buyukAksanliAEsle = false,
}) {
  final buffer = StringBuffer();
  for (final rune in metin.runes) {
    if ((rune >= 0x064B && rune <= 0x065F) ||
        rune == 0x0670 ||
        rune == 0x0307 ||
        (tatweelSil && rune == 0x0640)) {
      continue;
    }
    if (kesmeIsaretleriniSil &&
        (rune == 0x0027 ||
            rune == 0x2019 ||
            (genisKesmeIsaretleri && (rune == 0x2018 || rune == 0x02BC)))) {
      continue;
    }
    switch (rune) {
      case 0x0622:
      case 0x0623:
      case 0x0625:
      case 0x0671:
        buffer.write('ا');
      case 0x0629:
        buffer.write('ه');
      case 0x06C1:
      case 0x06D5:
        buffer.write(
          urduHehEsle ? 'ه' : String.fromCharCode(rune).toLowerCase(),
        );
      case 0x0649:
        buffer.write('ي');
      case 0x06CC:
        buffer.write(
          farscaYehKafEsle ? 'ي' : String.fromCharCode(rune).toLowerCase(),
        );
      case 0x06A9:
        buffer.write(
          farscaYehKafEsle ? 'ك' : String.fromCharCode(rune).toLowerCase(),
        );
      case 0x0130:
      case 0x0049:
      case 0x0131:
      case 0x00CE:
      case 0x00EE:
      case 0x0069:
        buffer.write('i');
      case 0x015E:
      case 0x015F:
        buffer.write('s');
      case 0x011E:
      case 0x011F:
        buffer.write('g');
      case 0x00DC:
      case 0x00FC:
      case 0x00DB:
      case 0x00FB:
        buffer.write('u');
      case 0x00D6:
      case 0x00F6:
        buffer.write('o');
      case 0x00C7:
      case 0x00E7:
        buffer.write('c');
      case 0x00C2:
      case 0x00E2:
        buffer.write('a');
      case 0x00E1:
      case 0x00E0:
        buffer.write(
          aksanliAEsle ? 'a' : String.fromCharCode(rune).toLowerCase(),
        );
      case 0x00C1:
      case 0x00C0:
        buffer.write(
          buyukAksanliAEsle ? 'a' : String.fromCharCode(rune).toLowerCase(),
        );
      default:
        buffer.write(String.fromCharCode(rune).toLowerCase());
    }
  }
  return buffer.toString();
}
