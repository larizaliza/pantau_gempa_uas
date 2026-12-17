import 'package:flutter/material.dart';

import '../models/earthquake.dart';
import '../services/earthquake_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/earthquake_card.dart';
import '../widgets/magnitude_badge.dart';
import 'about_screen.dart';
import 'detail_screen.dart';
import 'felt_screen.dart';

/// Cara mengurutkan daftar gempa.
enum SortMode { terbaru, magnitudo, kedalaman }

/// Halaman utama: mengambil data dari API BMKG dan menampilkannya.
///
/// Tampilan mengikuti status [Future] melalui [FutureBuilder]:
/// loading (menunggu server), success (data siap), dan error (gagal).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final EarthquakeApiService _service = EarthquakeApiService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<Earthquake>> _future;
  String _query = '';
  SortMode _sort = SortMode.terbaru;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchRecentEarthquakes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Memuat ulang dari awal (menampilkan status loading).
  void _reload() {
    setState(() {
      _future = _service.fetchRecentEarthquakes();
    });
  }

  /// Tarik untuk menyegarkan: data lama tetap tampil sampai data baru siap.
  Future<void> _refresh() async {
    try {
      final data = await _service.fetchRecentEarthquakes();
      if (!mounted) return;
      setState(() => _future = Future.value(data));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  int _compareDate(Earthquake a, Earthquake b) {
    final da = a.dateTime;
    final db = b.dateTime;
    if (da == null && db == null) return 0;
    if (da == null) return -1;
    if (db == null) return 1;
    return da.compareTo(db);
  }

  Earthquake _latestOf(List<Earthquake> all) =>
      all.reduce((a, b) => _compareDate(a, b) >= 0 ? a : b);

  List<Earthquake> _applyFilters(List<Earthquake> all) {
    final q = _query.trim().toLowerCase();
    final result = all
        .where((e) => q.isEmpty || e.region.toLowerCase().contains(q))
        .toList();

    switch (_sort) {
      case SortMode.terbaru:
        result.sort((a, b) => _compareDate(b, a));
        break;
      case SortMode.magnitudo:
        result.sort((a, b) => b.magnitude.compareTo(a.magnitude));
        break;
      case SortMode.kedalaman:
        result.sort((a, b) => b.depthKm.compareTo(a.depthKm));
        break;
    }
    return result;
  }

  String _sortLabel(SortMode mode) {
    switch (mode) {
      case SortMode.terbaru:
        return 'Terbaru';
      case SortMode.magnitudo:
        return 'Magnitudo terbesar';
      case SortMode.kedalaman:
        return 'Terdalam';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pantau Gempa'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          ),
          IconButton(
            tooltip: 'Tentang data',
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: FutureBuilder<List<Earthquake>>(
            future: _future,
            builder: (context, snapshot) {
              // 1. Loading
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const _LoadingView();
              }
              // 2. Error
              if (snapshot.hasError) {
                return _ErrorView(
                  message: '${snapshot.error}',
                  onRetry: _reload,
                );
              }
              // 3. Success
              final data = snapshot.data ?? [];
              if (data.isEmpty) {
                return const Center(child: Text('Belum ada data gempa.'));
              }
              return _buildContent(data);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(List<Earthquake> data) {
    final latest = _latestOf(data);
    final shown = _applyFilters(data);
    final maxMagnitude =
        data.fold<double>(0, (a, e) => e.magnitude > a ? e.magnitude : a);
    final tsunamiCount = data.where((e) => e.hasTsunamiPotential).length;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _LatestCard(earthquake: latest),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.format_list_numbered,
                  value: '${data.length}',
                  label: 'Gempa terkini',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.trending_up,
                  value: maxMagnitude.toStringAsFixed(1),
                  label: 'Magnitudo tertinggi',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.warning_amber_rounded,
                  value: '$tsunamiCount',
                  label: 'Potensi tsunami',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.vibration, color: AppTheme.accent),
              title: const Text('Gempa Dirasakan'),
              subtitle: const Text('Lihat daerah yang merasakan getaran'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FeltScreen()),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Cari wilayah, misalnya "Bengkulu"',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final mode in SortMode.values)
                ChoiceChip(
                  label: Text(_sortLabel(mode)),
                  selected: _sort == mode,
                  onSelected: (_) => setState(() => _sort = mode),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Daftar Gempa (${shown.length})',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (shown.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Tidak ada gempa yang cocok.')),
            )
          else
            for (final item in shown)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: EarthquakeCard(earthquake: item),
              ),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Memuat data gempa dari BMKG...'),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 56, color: Colors.black38),
            const SizedBox(height: 12),
            Text(
              'Data gagal dimuat',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu besar gempa terbaru di bagian atas.
class _LatestCard extends StatelessWidget {
  const _LatestCard({required this.earthquake});

  final Earthquake earthquake;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailScreen(earthquake: earthquake)),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.primary, AppTheme.primaryLight],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'GEMPA TERBARU',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                MagnitudeBadge(magnitude: earthquake.magnitude, size: 64),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        earthquake.region,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${earthquake.date} • ${earthquake.time}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Pill(
                  icon: Icons.vertical_align_bottom,
                  text: earthquake.depth,
                ),
                _Pill(
                  icon: Icons.place_outlined,
                  text: '${earthquake.latitudeLabel}, ${earthquake.longitudeLabel}',
                ),
                _Pill(
                  icon: earthquake.hasTsunamiPotential
                      ? Icons.warning_amber_rounded
                      : Icons.check_circle_outline,
                  text: earthquake.tsunamiPotential,
                  highlight: earthquake.hasTsunamiPotential,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text, this.highlight = false});

  final IconData icon;
  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlight
            ? Colors.red.withOpacity(0.85)
            : Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.accent, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
