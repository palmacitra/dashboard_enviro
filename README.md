# AQMS Dashboard

Air Quality Monitoring System Dashboard — aplikasi desktop untuk monitoring kualitas udara secara real-time, dilengkapi grafik tren, laporan PDF, dan manajemen data sensor.

Developed by [github.com/palmacitra](https://github.com/palmacitra)

---

## Tampilan Aplikasi

### Halaman Login
![Login](assets/images/screenshot_login.png)

### Dashboard Utama
![Dashboard](assets/images/screenshot_dashboard.png)

### Grafik Tren
![Grafik](assets/images/screenshot_grafik.png)

### Form Input Data
![Form Input](assets/images/screenshot_form.png)

### Export PDF
![PDF](assets/images/screenshot_pdf.png)

---

## Fitur

- Login dengan autentikasi username dan password
- Dashboard monitoring kualitas udara real-time
- Indikator status Normal, Waspada, dan Bahaya berdasarkan Nilai Ambang Batas (NAB)
- Input data manual dari form
- Grafik tren interaktif dengan garis NAB
- Statistik min, max, dan rata-rata per parameter
- Export laporan PDF lengkap dengan tabel statistik dan data historis
- Logout dengan konfirmasi
- Database lokal SQLite (data tersimpan permanen)

---

## Parameter yang Dipantau

| Parameter | Satuan | Nilai Ambang Batas (NAB) | Referensi Regulasi |
|-----------|--------|--------------------------|--------------------|
| PM2.5 | ug/m3 | 65 | PP 22/2021 |
| PM10 | ug/m3 | 150 | PP 22/2021 |
| CO | ug/m3 | 10.000 | - |
| CO2 | ppm | 1.000 | - |
| Suhu | C | - | - |
| Kelembaban | % | - | - |

---

## Teknologi

- Framework: Flutter (Dart)
- Database: SQLite (sqflite + sqflite_common_ffi)
- Grafik: fl_chart
- PDF: pdf + printing
- Platform: Linux, Windows, Android

---

## Instalasi dan Menjalankan

### Persyaratan
- Flutter SDK (stable channel)
- Dart SDK
- Linux: cmake, ninja-build, libgtk-3-dev, clang

### Clone repository
```bash
git clone https://github.com/palmacitra/dashboard-enviro.git
cd dashboard-enviro
```

### Install dependencies
```bash
flutter pub get
```

### Jalankan di Linux
```bash
flutter run -d linux
```

### Jalankan di Windows
```bash
flutter run -d windows
```

### Build release Linux
```bash
flutter build linux --release
```

### Build release Windows
```bash
flutter build windows --release
```

---

## Struktur Project

```
dashboard_enviro/
├── lib/
│   ├── main.dart              # Entry point dan halaman dashboard
│   ├── login_page.dart        # Halaman login
│   ├── form_input.dart        # Form input data sensor
│   ├── chart_page.dart        # Halaman grafik tren
│   ├── database_helper.dart   # Helper SQLite
│   └── pdf_helper.dart        # Helper generate PDF
├── assets/
│   └── images/
│       ├── screenshot_login.png
│       ├── screenshot_dashboard.png
│       ├── screenshot_grafik.png
│       ├── screenshot_form.png
│       └── screenshot_pdf.png
├── pubspec.yaml
└── README.md
```

---

## Akun Default

| Username | Password |
|----------|----------|
| admin | admin123 |
| operator | operator123 |

---

## Regulasi Referensi

- PP No. 22 Tahun 2021 tentang Penyelenggaraan Perlindungan dan Pengelolaan Lingkungan Hidup
- Permenaker No. 5 Tahun 2018 tentang Keselamatan dan Kesehatan Kerja Lingkungan Kerja
- Kepmen LH No. 48 Tahun 1996 tentang Baku Tingkat Kebisingan

---

## Lisensi

Hak cipta dilindungi. Software ini dikembangkan untuk kebutuhan monitoring lingkungan industri di Indonesia. (testing-purposes)

---

Developed by [github.com/palmacitra](https://github.com/palmacitra)
