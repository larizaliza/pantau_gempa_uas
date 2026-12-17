/// Model data satu kejadian gempa dari API BMKG.
///
/// Nama field pada JSON mengikuti respons BMKG (huruf awal kapital), misalnya
/// `Tanggal`, `Jam`, `Magnitude`, dan `Wilayah`. Nilai angka pada JSON BMKG
/// berupa teks (contoh `"5.2"`), sehingga perlu dikonversi.
class Earthquake {
  const Earthquake({
    required this.date,
    required this.time,
    required this.dateTime,
    required this.coordinates,
    required this.latitude,
    required this.longitude,
    required this.latitudeLabel,
    required this.longitudeLabel,
    required this.magnitude,
    required this.depth,
    required this.region,
    required this.tsunamiPotential,
  });

  /// Tanggal siap tampil, contoh "22 Okt 2026".
  final String date;

  /// Jam siap tampil, contoh "17:57:49 WIB".
  final String time;

  /// Waktu kejadian dalam UTC (dipakai untuk mengurutkan).
  final DateTime? dateTime;

  /// Koordinat mentah dari API, contoh "-3.11,102.14".
  final String coordinates;
  final double? latitude;
  final double? longitude;

  /// Contoh "3.11 LS" dan "102.14 BT".
  final String latitudeLabel;
  final String longitudeLabel;

  final double magnitude;

  /// Kedalaman siap tampil, contoh "120 km".
  final String depth;
  final String region;
  final String tsunamiPotential;

  /// Kedalaman dalam angka (kilometer), untuk pengurutan.
  double get depthKm =>
      double.tryParse(depth.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;

  /// True bila BMKG menyatakan gempa berpotensi tsunami.
  bool get hasTsunamiPotential {
    final text = tsunamiPotential.toLowerCase();
    return text.contains('tsunami') && !text.contains('tidak');
  }

  factory Earthquake.fromJson(Map<String, dynamic> json) {
    final parts = (json['Coordinates'] ?? '').toString().split(',');
    double? lat;
    double? lon;
    if (parts.length == 2) {
      lat = double.tryParse(parts[0].trim());
      lon = double.tryParse(parts[1].trim());
    }

    return Earthquake(
      date: (json['Tanggal'] ?? '-').toString(),
      time: (json['Jam'] ?? '-').toString(),
      dateTime: DateTime.tryParse((json['DateTime'] ?? '').toString()),
      coordinates: (json['Coordinates'] ?? '-').toString(),
      latitude: lat,
      longitude: lon,
      latitudeLabel: (json['Lintang'] ?? '-').toString(),
      longitudeLabel: (json['Bujur'] ?? '-').toString(),
      magnitude: double.tryParse((json['Magnitude'] ?? '').toString()) ?? 0,
      depth: (json['Kedalaman'] ?? '-').toString(),
      region: (json['Wilayah'] ?? '-').toString(),
      tsunamiPotential: (json['Potensi'] ?? '-').toString(),
    );
  }
}
