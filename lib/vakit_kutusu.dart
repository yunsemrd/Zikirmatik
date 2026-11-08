import 'package:flutter/material.dart';

class VakitKutusu extends StatelessWidget {
  final String baslik;
  final String? saat;
  const VakitKutusu({super.key, required this.baslik, this.saat});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(baslik,
            style: TextStyle(
                color: Colors.yellow[200],
                fontSize: 11,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(saat ?? "--:--",
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold)),
      ],
    );
  }
}