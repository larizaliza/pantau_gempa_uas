import 'package:flutter/material.dart';

import '../services/earthquake_api_service.dart';
import '../utils/helpers.dart';

/// Halaman informasi: sumber data, skala magnitudo, dan catatan penggunaan.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Data')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const _SectionCard(
                title: 'Pantau Gempa',
                child: Text(
                  'Aplikasi untuk memantau gempa terkini di Indonesia. Data diambil '
                  'langsung dari server BMKG setiap kali aplikasi dibuka atau '
                  'dimuat ulang.',
                  style: TextStyle(height: 1.5),
                ),
              ),
              const SizedBox(height: 12),
              _SectionCard(
                title: 'Sumber Data',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Badan Meteorologi, Klimatologi, dan Geofisika (BMKG).',
                      style: TextStyle(height: 1.5),
                    ),
                    SizedBox(height: 8),
                    SelectableText(
                      EarthquakeApiService.endpoint,
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _SectionCard(
                title: 'Skala Magnitudo (klasifikasi umum)',
                child: Column(
                  children: const [
                    _ScaleRow(magnitude: 5.0, label: 'Sedang', range: '5,0 – 5,9'),
                    SizedBox(height: 8),
                    _ScaleRow(magnitude: 6.0, label: 'Kuat', range: '6,0 – 6,9'),
                    SizedBox(height: 8),
                    _ScaleRow(magnitude: 7.0, label: 'Besar', range: '7,0 ke atas'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const _SectionCard(
                title: 'Catatan',
                child: Text(
                  'Aplikasi ini dibuat untuk keperluan tugas perkuliahan. Untuk '
                  'informasi resmi dan peringatan dini, selalu rujuk BMKG.',
                  style: TextStyle(height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _ScaleRow extends StatelessWidget {
  const _ScaleRow({
    required this.magnitude,
    required this.label,
    required this.range,
  });

  final double magnitude;
  final String label;
  final String range;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: magnitudeColor(magnitude),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const Spacer(),
        Text(range, style: const TextStyle(color: Colors.black54)),
      ],
    );
  }
}
