import 'package:flutter/material.dart';
import '../kerahat_service.dart';
import '../languages.dart';

class KerahatCard extends StatelessWidget {
  final KerahatVakitleri kerahat;

  const KerahatCard({super.key, required this.kerahat});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.fromLTRB(10, 4, 10, 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(180),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0x80FFD600), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ceviri('kerahat_baslik'),
              style: TextStyle(
                color: Colors.orange[200],
                fontSize: 14,
                fontWeight: FontWeight.bold,
                decoration: TextDecoration.underline,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '☀️ ${ceviri('kerahat_sabah')}: ${kerahat.sabahBitis}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '🕌 ${ceviri('kerahat_ogle')}: ${kerahat.ogleBaslangic}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '🌙 ${ceviri('kerahat_aksam')}: ${kerahat.aksamBaslangic}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
