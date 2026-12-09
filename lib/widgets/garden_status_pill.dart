import 'package:flutter/material.dart';

/// Penanda bahwa sebuah tanaman kebun sudah waktunya disiram.
class GardenStatusPill extends StatelessWidget {
  const GardenStatusPill({super.key});

  static const _background = Color(0xFFFFF1D6);
  static const _ink = Color(0xFF7A4E08);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFEBCB95)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A243D2A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.water_drop, size: 12, color: _ink),
          SizedBox(width: 4),
          Text(
            'Perlu disiram',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
        ],
      ),
    );
  }
}
