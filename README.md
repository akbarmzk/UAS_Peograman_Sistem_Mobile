# FinTrack - Aplikasi Pencatatan Keuangan Pribadi

**FinTrack** merupakan aplikasi pencatatan keuangan pribadi yang dibuat menggunakan Flutter. Aplikasi ini dibuat untuk membantu pengguna mengatur keuangan sehari-hari, mulai dari mencatat pemasukan dan pengeluaran hingga melihat laporan keuangan setiap bulan.

Aplikasi ini menggunakan Firebase sebagai database online dan SQLite untuk menyimpan data secara lokal, sehingga beberapa fitur tetap bisa digunakan ketika tidak ada koneksi internet.

## Fitur Aplikasi

- **Login dan Registrasi**  
  Pengguna dapat membuat akun dan masuk menggunakan email dan password.

- **Dashboard**  
  Menampilkan jumlah saldo, total pemasukan, pengeluaran, dan beberapa transaksi terbaru.

- **Transaksi**  
  Pengguna dapat menambahkan, mengubah, melihat, dan menghapus data pemasukan maupun pengeluaran.

- **Riwayat Transaksi**  
  Menampilkan daftar transaksi yang dilengkapi fitur pencarian dan filter.

- **Kategori**  
  Menyediakan kategori pemasukan dan pengeluaran. Pengguna juga bisa menambahkan kategori sendiri.

- **Laporan Keuangan**  
  Menampilkan ringkasan keuangan bulanan dalam bentuk grafik agar lebih mudah dipahami.

- **Ekspor CSV**  
  Data laporan keuangan dapat diekspor ke dalam format CSV.

- **Pengingat Harian**  
  Terdapat notifikasi pengingat agar pengguna tidak lupa mencatat transaksi.

- **Mode Offline**  
  Data transaksi dapat disimpan secara lokal dan disinkronkan ke Firebase ketika koneksi internet tersedia kembali.

## Teknologi yang Digunakan

Beberapa teknologi dan package yang digunakan dalam pengembangan aplikasi ini:

- Flutter dan Dart
- GetX
- Firebase Authentication
- Cloud Firestore
- SQLite (sqflite)
- fl_chart
- Shared Preferences
- Flutter Local Notifications
- Google Fonts
- Connectivity Plus

## Struktur Project

```text
lib/
├── main.dart
├── app/
│   ├── bindings/
│   ├── constants/
│   ├── routes/
│   ├── theme/
│   └── utils/
├── data/
│   ├── models/
│   ├── providers/
│   ├── repositories/
│   └── services/
├── modules/
│   ├── splash/
│   ├── onboarding/
│   ├── auth/
│   ├── main_shell/
│   ├── dashboard/
│   ├── transaction/
│   ├── history/
│   ├── category/
│   ├── report/
│   └── profile/
└── widgets/
```

## Cara Menjalankan Project

1. Clone repository:

   ```bash
   git clone https://github.com/akbarmzk/UAS_Peograman_Sistem_Mobile.git
   ```

2. Masuk ke folder project:

   ```bash
   cd My_App
   ```

3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Konfigurasikan Firebase sesuai project yang digunakan. Untuk Android, letakkan file `google-services.json` di folder `android/app/`.

5. Jalankan aplikasi:

   ```bash
   flutter run
   ```

## Build APK

Untuk membuat APK release, jalankan:

```bash
flutter build apk --release
```

Hasil APK dapat ditemukan di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

**Project UAS Pemrograman Sistem Mobile**

Kelas: A
Kelompok: 2

Dikembangkan oleh:
1. Muhammad Akbar Muzaki (3337240019)
2. Faishal Danni (3337240072)
3. Zahra Ria Wulandari (3337240092)
