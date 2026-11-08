import 'package:flutter/material.dart';

class VakitSatiri extends StatelessWidget {
  final String baslik;
  final String? saat;
  const VakitSatiri({super.key, required this.baslik, this.saat});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(baslik, style: const TextStyle(color: Colors.white, fontSize: 16)),
          Text(saat ?? "--:--",
              style: TextStyle(
                  color: Colors.yellow[300],
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}