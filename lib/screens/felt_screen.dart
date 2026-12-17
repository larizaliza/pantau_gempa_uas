import 'package:flutter/material.dart';

import '../models/felt_earthquake.dart';
import '../services/earthquake_api_service.dart';
import '../widgets/magnitude_badge.dart';

/// Halaman gempa dirasakan, dengan status loading, success, dan error.
class FeltScreen extends StatefulWidget {
  const FeltScreen({super.key});

  @override
  State<FeltScreen> createState() => _FeltScreenState();
}

class _FeltScreenState extends State<FeltScreen> {
  final EarthquakeApiService _service = EarthquakeApiService();
  late Future<List<FeltEarthquake>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchFeltEarthquakes();
  }

  void _reload() {
    setState(() {
      _future = _service.fetchFeltEarthquakes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gempa Dirasakan'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: FutureBuilder<List<FeltEarthquake>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off,
                            size: 56, color: Colors.black38),
                        const SizedBox(height: 12),
                        Text('${snapshot.error}', textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _reload,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final data = snapshot.data ?? [];
              if (data.isEmpty) {
                return const Center(child: Text('Belum ada data.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: data.length,
                itemBuilder: (context, index) => _FeltCard(data[index]),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Kartu yang bisa diketuk untuk melihat daerah yang merasakan.
class _FeltCard extends StatelessWidget {
  const _FeltCard(this.quake);

  final FeltEarthquake quake;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: MagnitudeBadge(magnitude: quake.magnitude, size: 48),
        title: Text(
          quake.region,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${quake.date} • ${quake.time}\n'
            'Kedalaman ${quake.depth}'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dirasakan di (skala MMI):'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final place in quake.felt) Chip(label: Text(place)),
            ],
          ),
        ],
      ),
    );
  }
}
