# Pantau Gempa

Aplikasi mobile Flutter untuk memantau gempa terkini di Indonesia berdasarkan
data resmi BMKG. Dibuat untuk tugas Ujian Akhir Semester (pengembangan dari UTS) mata kuliah
Pemrograman Mobile (Kelas B).

## Deskripsi

Pantau Gempa mengambil daftar gempa terkini dari API BMKG melalui permintaan
HTTP, mengubah respons JSON menjadi objek Dart, lalu menampilkannya dalam
daftar yang dapat dicari dan diurutkan. Pengguna dapat membuka detail setiap
gempa, termasuk waktu, koordinat, kedalaman, dan potensi tsunami.

## Fitur Utama

- **Gempa terbaru** ditampilkan pada kartu besar di bagian atas.
- **Ringkasan**: jumlah gempa, magnitudo tertinggi, dan jumlah gempa berpotensi tsunami.
- **Pencarian wilayah** (contoh: "Bengkulu").
- **Pengurutan**: terbaru, magnitudo terbesar, atau terdalam.
- **Halaman detail** gempa dengan tombol salin koordinat.
- **Penanganan status data** dengan `FutureBuilder`: loading, success, dan error
  (dengan tombol "Coba Lagi").
- **Tarik untuk menyegarkan** data tanpa mengosongkan daftar.
- **Halaman Tentang Data**: sumber data dan skala magnitudo.

## Teknologi dan Package

| Teknologi | Fungsi |
| --- | --- |
| Flutter dan Dart | Framework dan bahasa pemrograman |
| [`http`](https://pub.dev/packages/http) | Mengirim permintaan HTTP ke API |
| `flutter_test` | Pengujian unit pada model data |

Pemrograman asinkron memakai `async`/`await`, `Future`, dan `FutureBuilder`.

## Sumber Data (API)

Data berasal dari Badan Meteorologi, Klimatologi, dan Geofisika (BMKG):

```
GET https://data.bmkg.go.id/DataMKG/TEWS/gempaterkini.json
```

Struktur respons (dipersingkat):

```json
{
  "Infogempa": {
    "gempa": [
      {
        "Tanggal": "22 Okt 2026",
        "Jam": "17:57:49 WIB",
        "DateTime": "2026-10-22T10:57:49+00:00",
        "Coordinates": "-3.11,102.14",
        "Lintang": "3.11 LS",
        "Bujur": "102.14 BT",
        "Magnitude": "5.2",
        "Kedalaman": "120 km",
        "Wilayah": "6 km BaratLaut LEBONG-BENGKULU",
        "Potensi": "Tidak berpotensi tsunami"
      }
    ]
  }
}
```

Tidak semua field dipakai. Aplikasi menampilkan field yang relevan dengan tujuan
pemantauan gempa. Sumber data: BMKG.

## Struktur Proyek

```
lib/
├── main.dart                          # titik masuk aplikasi
├── models/earthquake.dart             # class model + fromJson
├── services/earthquake_api_service.dart  # permintaan HTTP dan penanganan error
├── screens/
│   ├── home_screen.dart               # daftar gempa (FutureBuilder)
│   ├── detail_screen.dart             # detail satu gempa
│   └── about_screen.dart              # sumber data dan skala magnitudo
├── widgets/                           # kartu gempa dan lencana magnitudo
├── theme/app_theme.dart               # warna dan tema
└── utils/helpers.dart                 # warna dan label magnitudo
test/widget_test.dart                  # pengujian unit model
```

## Cara Menjalankan

Prasyarat: [Flutter SDK](https://docs.flutter.dev/get-started/install) dan
emulator Android atau perangkat fisik dengan koneksi internet.

1. Clone repositori dan masuk ke foldernya:
   ```bash
   git clone <url-repositori>
   cd pantau_gempa
   ```
2. Buat folder platform (android, ios, dll.) bila belum ada:
   ```bash
   flutter create .
   ```
3. Tambahkan izin internet agar aplikasi dapat mengakses API. Buka
   `android/app/src/main/AndroidManifest.xml` lalu tambahkan baris berikut di
   atas tag `<application>`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
4. Unduh dependensi:
   ```bash
   flutter pub get
   ```
5. Jalankan aplikasi:
   ```bash
   flutter run
   ```
6. (Opsional) Jalankan pengujian:
   ```bash
   flutter test
   ```

## Catatan

Aplikasi ini dibuat untuk keperluan pembelajaran. Untuk informasi resmi dan
peringatan dini gempa, rujuk BMKG.

## Fitur Baru UAS: Halaman Gempa Dirasakan
Diakses dari kartu "Gempa Dirasakan" di beranda. Menampilkan gempa yang dirasakan warga
beserta daerah dan skala MMI (ketuk kartu), dengan status loading, error, dan tombol Coba Lagi.

- Sumber data: https://data.bmkg.go.id/DataMKG/TEWS/gempadirasakan.json
- Package: http
- Cara menjalankan: `flutter pub get` lalu `flutter run`
