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

  factory KerahatVakitleri.hesapla(Map<String, dynamic> vakitler) {
    try {
      final now = DateTime.now();

      final gunesStr = vakitler['Sunrise']?.toString() ?? vakitler['gunes']?.toString() ?? '06:00';
      final ogleStr = vakitler['Dhuhr']?.toString() ?? vakitler['ogle']?.toString() ?? '13:00';
      final aksamStr = vakitler['Maghrib']?.toString() ?? vakitler['aksam']?.toString() ?? '19:00';

      // Sabah Kerahati Bitişi: Güneş doğuşu + 45 dakika
      final gunesParts = gunesStr.split(':');
      final gunesBit = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(gunesParts[0].trim()),
        int.parse(gunesParts[1].trim()),
      ).add(const Duration(minutes: 45));

      final sabahBitisStr =
          '${gunesBit.hour.toString().padLeft(2, '0')}:${gunesBit.minute.toString().padLeft(2, '0')}';

      // Öğle Kerahati Başlangıcı: Öğle ezanı - 45 dakika
      final ogleParts = ogleStr.split(':');
      final ogleBas = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(ogleParts[0].trim()),
        int.parse(ogleParts[1].trim()),
      ).subtract(const Duration(minutes: 45));

      final ogleBaslangicStr =
          '${ogleBas.hour.toString().padLeft(2, '0')}:${ogleBas.minute.toString().padLeft(2, '0')}';

      // Akşam Kerahati Başlangıcı: Akşam ezanı - 45 dakika
      final aksamParts = aksamStr.split(':');
      final aksamBas = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(aksamParts[0].trim()),
        int.parse(aksamParts[1].trim()),
      ).subtract(const Duration(minutes: 45));

      final aksamBaslangicStr =
          '${aksamBas.hour.toString().padLeft(2, '0')}:${aksamBas.minute.toString().padLeft(2, '0')}';

      return KerahatVakitleri(
        sabahBitis: sabahBitisStr,
        ogleBaslangic: ogleBaslangicStr,
        aksamBaslangic: aksamBaslangicStr,
      );
    } catch (_) {
      return KerahatVakitleri.bos();
    }
  }
}
