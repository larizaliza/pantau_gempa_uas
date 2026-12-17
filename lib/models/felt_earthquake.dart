/// Model satu gempa dirasakan dari `gempadirasakan.json` BMKG.
class FeltEarthquake {
  const FeltEarthquake({
    required this.date,
    required this.time,
    required this.magnitude,
    required this.depth,
    required this.region,
    required this.felt,
  });

  final String date;
  final String time;
  final double magnitude;
  final String depth;
  final String region;

  /// Daerah yang merasakan beserta skala MMI, contoh "III Palu".
  final List<String> felt;

  factory FeltEarthquake.fromJson(Map<String, dynamic> json) {
    return FeltEarthquake(
      date: (json['Tanggal'] ?? '-').toString(),
      time: (json['Jam'] ?? '-').toString(),
      magnitude: double.tryParse((json['Magnitude'] ?? '').toString()) ?? 0,
      depth: (json['Kedalaman'] ?? '-').toString(),
      region: (json['Wilayah'] ?? '-').toString(),
      // BMKG memisahkan tiap daerah dengan koma.
      felt: (json['Dirasakan'] ?? '')
          .toString()
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(),
    );
  }
}
