import 'package:flutter_test/flutter_test.dart';
import 'package:pantau_gempa/models/earthquake.dart';

/// Contoh satu item gempa dengan bentuk yang sama seperti respons BMKG.
const Map<String, dynamic> _sample = {
  'Tanggal': '22 Okt 2026',
  'Jam': '17:57:49 WIB',
  'DateTime': '2026-10-22T10:57:49+00:00',
  'Coordinates': '-3.11,102.14',
  'Lintang': '3.11 LS',
  'Bujur': '102.14 BT',
  'Magnitude': '5.2',
  'Kedalaman': '120 km',
  'Wilayah': '6 km BaratLaut LEBONG-BENGKULU',
  'Potensi': 'Tidak berpotensi tsunami',
};

void main() {
  group('Earthquake.fromJson', () {
    test('mengubah teks JSON menjadi tipe data yang sesuai', () {
      final quake = Earthquake.fromJson(_sample);

      expect(quake.magnitude, 5.2);
      expect(quake.latitude, -3.11);
      expect(quake.longitude, 102.14);
      expect(quake.depthKm, 120);
      expect(quake.region, '6 km BaratLaut LEBONG-BENGKULU');
      expect(quake.dateTime, isNotNull);
    });

    test('mengenali gempa tanpa potensi tsunami', () {
      expect(Earthquake.fromJson(_sample).hasTsunamiPotential, isFalse);
    });

    test('mengenali gempa berpotensi tsunami', () {
      final quake = Earthquake.fromJson({..._sample, 'Potensi': 'Berpotensi tsunami'});
      expect(quake.hasTsunamiPotential, isTrue);
    });

    test('tidak crash bila ada field yang hilang', () {
      final quake = Earthquake.fromJson(const {});

      expect(quake.magnitude, 0);
      expect(quake.latitude, isNull);
      expect(quake.region, '-');
    });
  });
}
