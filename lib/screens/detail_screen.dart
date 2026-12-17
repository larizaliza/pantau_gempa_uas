import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/earthquake.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/magnitude_badge.dart';

/// Halaman detail satu kejadian gempa.
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.earthquake});

  final Earthquake earthquake;

  Future<void> _copyCoordinates(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: earthquake.coordinates));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Koordinat disalin')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = magnitudeColor(earthquake.magnitude);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Gempa')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    MagnitudeBadge(magnitude: earthquake.magnitude, size: 96),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Gempa ${magnitudeLabel(earthquake.magnitude)}',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      earthquake.region,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    _InfoRow(
                      icon: Icons.schedule,
                      title: 'Waktu kejadian',
                      value: '${earthquake.date}, ${earthquake.time}',
                    ),
                    const Divider(height: 24),
                    _InfoRow(
                      icon: Icons.my_location,
                      title: 'Koordinat',
                      value:
                          '${earthquake.latitudeLabel}, ${earthquake.longitudeLabel}',
                    ),
                    const Divider(height: 24),
                    _InfoRow(
                      icon: Icons.vertical_align_bottom,
                      title: 'Kedalaman',
                      value: earthquake.depth,
                    ),
                    const Divider(height: 24),
                    _InfoRow(
                      icon: earthquake.hasTsunamiPotential
                          ? Icons.warning_amber_rounded
                          : Icons.check_circle_outline,
                      title: 'Potensi tsunami',
                      value: earthquake.tsunamiPotential,
                      valueColor:
                          earthquake.hasTsunamiPotential ? Colors.red : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _copyCoordinates(context),
                icon: const Icon(Icons.copy),
                label: const Text('Salin koordinat'),
              ),
              const SizedBox(height: 16),
              const Text(
                'Sumber data: BMKG (Badan Meteorologi, Klimatologi, dan Geofisika).',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String title;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppTheme.accent),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: valueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
