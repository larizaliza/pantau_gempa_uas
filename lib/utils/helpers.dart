import 'package:flutter/material.dart';

/// Warna penanda berdasarkan kekuatan gempa.
Color magnitudeColor(double magnitude) {
  if (magnitude >= 6.0) return const Color(0xFFD32F2F); // kuat
  if (magnitude >= 5.5) return const Color(0xFFEF6C00); // cukup besar
  return const Color(0xFFF9A825); // sedang
}

/// Kategori kekuatan gempa (klasifikasi umum berdasarkan magnitudo).
String magnitudeLabel(double magnitude) {
  if (magnitude >= 7.0) return 'Besar';
  if (magnitude >= 6.0) return 'Kuat';
  return 'Sedang';
}
