class KerahatVakitleri {
  final String sabahBitis;
  final String ogleBaslangic;
  final String aksamBaslangic;

  const KerahatVakitleri({
    required this.sabahBitis,
    required this.ogleBaslangic,
    required this.aksamBaslangic,
  });

  factory KerahatVakitleri.bos() {
    return const KerahatVakitleri(
      sabahBitis: "--:--",
      ogleBaslangic: "--:--",
      aksamBaslangic: "--:--",
    );
  }

  bool get bosMu =>
      sabahBitis == "--:--" &&
      ogleBaslangic == "--:--" &&
      aksamBaslangic == "--:--";

  factory KerahatVakitleri.hesapla(Map<String, dynamic> vakitler) {
    try {
      final gunesStr = _ilkDolu(vakitler['Sunrise'], vakitler['gunes']);
      final ogleStr = _ilkDolu(vakitler['Dhuhr'], vakitler['ogle']);
      final aksamStr = _ilkDolu(vakitler['Maghrib'], vakitler['aksam']);

      if (gunesStr == null || ogleStr == null || aksamStr == null) {
        return KerahatVakitleri.bos();
      }

      return KerahatVakitleri(
        sabahBitis: saatEkle(gunesStr, 45),
        ogleBaslangic: saatEkle(ogleStr, -45),
        aksamBaslangic: saatEkle(aksamStr, -45),
      );
    } catch (_) {
      return KerahatVakitleri.bos();
    }
  }

  static String? _ilkDolu(dynamic birincil, dynamic yedek) {
    final a = birincil?.toString().trim() ?? '';
    if (a.isNotEmpty) return a;
    final b = yedek?.toString().trim() ?? '';
    return b.isNotEmpty ? b : null;
  }

  static final RegExp _saatRegex =
      RegExp(r'^(\d{1,2})\s*:\s*(\d{1,2})(?=$|\s|\(|:)');

  static String saatEkle(String saat, int dakika) {
    final eslesme = _saatRegex.firstMatch(saat.trim());
    if (eslesme == null) {
      throw const FormatException('Geçersiz saat biçimi');
    }
    final saatDegeri = int.parse(eslesme.group(1)!);
    final dakikaDegeri = int.parse(eslesme.group(2)!);
    if (saatDegeri < 0 ||
        saatDegeri > 23 ||
        dakikaDegeri < 0 ||
        dakikaDegeri > 59) {
      throw const FormatException('Geçersiz saat aralığı');
    }

    var toplamDakika =
        (saatDegeri * 60 + dakikaDegeri + dakika) % (24 * 60);
    if (toplamDakika < 0) toplamDakika += 24 * 60;

    final yeniSaat = (toplamDakika ~/ 60).toString().padLeft(2, '0');
    final yeniDakika = (toplamDakika % 60).toString().padLeft(2, '0');
    return '$yeniSaat:$yeniDakika';
  }
}
