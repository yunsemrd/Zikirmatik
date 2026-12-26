import 'saat_format.dart';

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

  static String saatEkle(String saat, int dakika) {
    final bazDakika = dakikaDegeri(saat);
    if (bazDakika == null) {
      throw const FormatException('Geçersiz saat biçimi');
    }
    return dakikaGoster(bazDakika + dakika);
  }
}
