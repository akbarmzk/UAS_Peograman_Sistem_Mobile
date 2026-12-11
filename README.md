<<<<<<< HEAD
# FinTrack — Personal Finance Management App

> **"Kelola Uang, Atur Masa Depan"**

FinTrack adalah aplikasi mobile pencatatan keuangan pribadi berbasis **Flutter & Dart** yang dirancang untuk membantu mahasiswa, pekerja, dan pengguna umum dalam mencatat pemasukan dan pengeluaran, memantau saldo secara *real-time*, mengelompokkan transaksi berdasarkan kategori, melihat laporan visual bulanan, serta mengekspor laporan ke format CSV dengan dukungan **offline-first (SQLite + Cloud Firestore)**.

---

## Fitur Utama

1. **Autentikasi Pengguna (Firebase Authentication)**
   - Registrasi akun baru dengan penyimpanan profil ke Cloud Firestore serta *seeding* kategori default otomatis.
   - Login dengan validasi form, *toggle* visibilitas password, dan sesi persisten.
2. **Dashboard / Home**
   - Sapaan personal dan tanggal hari ini (format Indonesia).
   - Kartu Total Saldo *real-time* dengan fitur sembunyikan/tampilkan nominal (ikon mata).
   - Ringkasan pemasukan & pengeluaran bulan berjalan + grafik batang (`fl_chart`).
   - Daftar transaksi terbaru & indikator status sinkronisasi (*Online / Offline / Sync*).
3. **CRUD Transaksi Lengkap (Offline-First)**
   - Tambah, lihat detail, edit, dan hapus transaksi (dengan dialog konfirmasi).
   - Perhitungan nominal menggunakan **integer Rupiah (IDR)** agar bebas dari kesalahan pembulatan *floating-point*.
   - Transaksi yang dibuat/diubah saat offline disimpan di SQLite (`sqflite`) dan otomatis disinkronkan ke Cloud Firestore saat koneksi kembali tersedia.
4. **Riwayat & Filter Transaksi**
   - Pencarian berdasarkan deskripsi atau nama kategori.
   - Filter berdasarkan jenis (*Semua / Pemasukan / Pengeluaran*), rentang tanggal, dan kategori.
5. **Kategori Transaksi**
   - Kategori default Pemasukan (*Uang Saku, Gaji, Freelance, Bonus, Beasiswa, Lainnya*) dan Pengeluaran (*Makanan, Transportasi, Pendidikan, Belanja, Hiburan, Kesehatan, Tagihan, Lainnya*).
   - Dukungan menambah kategori kustom dengan ikon dan warna pilihan.
6. **Laporan Keuangan & Ekspor CSV**
   - Filter laporan per bulan, total pemasukan, total pengeluaran, dan selisih bulanan.
   - Grafik batang perbandingan Pemasukan vs Pengeluaran dan grafik donat (*PieChart*) pengeluaran per kategori.
   - Informasi kategori pengeluaran terbesar & ekspor laporan bulanan ke file `.csv`.
7. **Pengingat Harian (Local Notification)**
   - Pengingat terjadwal harian menggunakan `flutter_local_notifications` yang dapat diaktifkan/nonaktifkan dan diatur waktunya.

---

## Struktur Folder

```text
lib/
├── main.dart
├── app/
│   ├── bindings/         # InitialBinding (GetX DI)
│   ├── constants/        # AppColors, AppConstants, DefaultCategories
│   ├── routes/           # AppRoutes & AppPages
│   ├── theme/            # AppTheme (Material 3 + Google Fonts Poppins/Inter)
│   └── utils/            # AppFormatters (IDR & tanggal id_ID), AppValidators
├── data/
│   ├── models/           # UserModel, TransactionModel, CategoryModel
│   ├── providers/        # LocalDbProvider (SQLite), FirestoreProvider
│   ├── repositories/     # AuthRepository, CategoryRepository, TransactionRepository
│   └── services/         # ConnectivityService, SyncService, NotificationService, CsvExportService
├── modules/
│   ├── splash/           # Splash Screen & cek sesi
│   ├── onboarding/       # 3 halaman pengenalan
│   ├── auth/             # Login & Register
│   ├── main_shell/       # Bottom Navigation (4 tab) + FAB
│   ├── dashboard/        # Halaman utama
│   ├── transaction/      # Form Tambah/Edit & Detail Transaksi
│   ├── history/          # Riwayat, pencarian, & filter
│   ├── category/         # Daftar & tambah kategori kustom
│   ├── report/           # Grafik laporan bulanan & ekspor CSV
│   └── profile/          # Profil, sync manual, pengingat harian, logout
└── widgets/              # FinTrackCard, TransactionTile, StateViews, ConfirmDialog
```

---

## Teknologi & Dependencies

- `get` — State management, dependency injection, dan navigasi
- `firebase_core`, `firebase_auth`, `cloud_firestore` — Autentikasi & database cloud
- `sqflite`, `path` — Penyimpanan lokal SQLite untuk mode offline
- `fl_chart` — Visualisasi grafik batang & pie chart
- `shared_preferences` — Preferensi lokal (onboarding, hide balance, jadwal pengingat)
- `flutter_local_notifications`, `timezone` — Pengingat pencatatan harian terjadwal
- `csv`, `path_provider`, `share_plus` — Ekspor dan berbagi laporan CSV
- `intl` — Format mata uang Rupiah (IDR) dan tanggal Indonesia
- `google_fonts` — Tipografi Poppins & Inter
- `uuid`, `connectivity_plus` — ID unik offline-first & deteksi status jaringan

---

## Konfigurasi Firebase & Instalasi

1. **Clone repository** dan masuk ke direktori proyek:
   ```bash
   flutter pub get
   ```
2. **Konfigurasi Firebase Android:**
   - Buat project di [Firebase Console](https://console.firebase.google.com/).
   - Aktifkan **Authentication** (provider *Email/Password*) dan **Cloud Firestore**.
   - Daftarkan aplikasi Android dengan `applicationId`: `com.fintrack.fintrack`.
   - Unduh file `google-services.json` dan letakkan di `android/app/google-services.json`.
   - Deploy aturan keamanan dari file `firestore.rules` ke Firebase Console / CLI:
     ```bash
     firebase deploy --only firestore:rules
     ```
3. **Menjalankan Aplikasi:**
   ```bash
   flutter run
   ```

---

## Pengujian & Build APK Release

```bash
flutter analyze
flutter test
flutter build apk --release
```

File APK release akan dihasilkan pada `build/app/outputs/flutter-apk/app-release.apk`.
=======
# UAS_Peograman_Sistem_Mobile
>>>>>>> d631104ec3f2f5e570ca610f8b0afa0993e874ce
