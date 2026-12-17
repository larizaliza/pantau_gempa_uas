import 'package:flutter/material.dart';

import '../models/earthquake.dart';
import '../screens/detail_screen.dart';
import 'magnitude_badge.dart';

/// Kartu satu kejadian gempa pada daftar. Menekan kartu membuka halaman detail.
class EarthquakeCard extends StatelessWidget {
  const EarthquakeCard({super.key, required this.earthquake});

  final Earthquake earthquake;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailScreen(earthquake: earthquake),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              MagnitudeBadge(magnitude: earthquake.magnitude),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      earthquake.region,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${earthquake.date} • ${earthquake.time}',
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 10,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.vertical_align_bottom,
                              size: 14,
                              color: Colors.black54,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              earthquake.depth,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        if (earthquake.hasTsunamiPotential)
                          const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                size: 14,
                                color: Colors.red,
                              ),
                              SizedBox(width: 2),
                              Text(
                                'Potensi tsunami',
                                style: TextStyle(fontSize: 12, color: Colors.red),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }
}
