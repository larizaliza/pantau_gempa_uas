import 'package:flutter/material.dart';

import '../utils/helpers.dart';

/// Lingkaran berwarna yang menampilkan magnitudo gempa.
class MagnitudeBadge extends StatelessWidget {
  const MagnitudeBadge({super.key, required this.magnitude, this.size = 56});

  final double magnitude;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: magnitudeColor(magnitude),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        magnitude.toStringAsFixed(1),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.34,
        ),
      ),
    );
  }
}
