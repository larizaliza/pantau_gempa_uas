import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/earthquake.dart';
import '../models/felt_earthquake.dart';

/// Kesalahan saat mengambil atau memproses data dari API.
/// Pesannya sudah berupa kalimat yang siap ditampilkan ke pengguna.
class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Layanan untuk mengambil daftar gempa terkini dari API BMKG.
class EarthquakeApiService {
  /// 15 gempa terkini (magnitudo 5,0 ke atas) dari BMKG.
  static const String endpoint =
      'https://data.bmkg.go.id/DataMKG/TEWS/gempaterkini.json';

  /// Gempa yang getarannya dirasakan warga.
  static const String feltEndpoint =
      'https://data.bmkg.go.id/DataMKG/TEWS/gempadirasakan.json';

  Future<List<Earthquake>> fetchRecentEarthquakes() =>
      _fetch(endpoint, Earthquake.fromJson);

  Future<List<FeltEarthquake>> fetchFeltEarthquakes() =>
      _fetch(feltEndpoint, FeltEarthquake.fromJson);

  /// Mengambil data secara asinkron: kirim permintaan HTTP, periksa status,
  /// ubah JSON menjadi objek. Semua kegagalan menjadi [ApiException].
  Future<List<T>> _fetch<T>(
    String url,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    try {
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw ApiException('Server mengembalikan kode ${response.statusCode}.');
      }

      final decoded =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final info = decoded['Infogempa'] as Map<String, dynamic>;
      final items = info['gempa'] as List<dynamic>;

      return items
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Koneksi timeout. Periksa jaringan internet Anda.');
    } on FormatException {
      throw ApiException('Data dari server tidak dapat dibaca.');
    } on TypeError {
      throw ApiException('Struktur data dari server tidak sesuai.');
    } catch (_) {
      throw ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    }
  }
}
