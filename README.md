# 📘 Dokumentasi Proyek: Eco Patrol (Handover Fase 1)

**Status Terakhir:** Selesai Pengerjaan Mahasiswa 1 (Authentication & Setup Dasar)
**Tanggal Update:** 7 Desember 2025

---

## 🛠️ 1. Tech Stack & Library Utama

Proyek ini menggunakan beberapa library kunci yang wajib dipahami agar coding tetap konsisten:

- **State Management**: `flutter_riverpod` (Jangan pakai `Provider` biasa atau `GetX` agar tidak bentrok).
- **Database:** `cloud_firestore` (NoSQL).
- Authentication: `firebase_auth`.
- **Storage Gambar: ImgBB API** (via `http request`).
- **Struktur Folder:** _Feature-based_ (folder `screens`, `providers`, `services`).

---

## 📂 2. Struktur Folder & File Penting

Berikut adalah peta lokasi file yang sudah dikerjakan dan tempat teman-teman harus melanjutkannya:

```Plaintext

lib/
├── core/
│   └── constants/
│       └── app_strings.dart  <-- SIMPAN API KEY DISINI (ImgBB, dll)
├── models/
│   └── report_model.dart     <-- Model data laporan (ID, Judul, Foto, Lokasi)
├── providers/
│   └── auth_provider.dart    <-- LOGIKA UTAMA LOGIN/REGISTER & DATA USER
├── services/
│   └── api/
│       └── imgbb_service.dart <-- SIAP PAKAI: Service upload gambar
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart    (Selesai ✅)
│   │   └── register_screen.dart (Selesai ✅ - Otomatis simpan role 'warga')
│   ├── dashboard/
│   │   └── dashboard_screen.dart (DUMMY ⚠️ - Tugas Mahasiswa 3)
│   ├── report/
│   │   ├── add_report_screen.dart    (TODO 📝 - Tugas Mahasiswa 2)
│   │   └── detail_report_screen.dart (TODO 📝 - Tugas Mahasiswa 4)
│   └── settings/
│       └── settings_screen.dart (Selesai ✅ - Fitur Logout ada disini)
└── main.dart (Sudah ada logika bypass login otomatis)
```

### ✅ 3. Fitur yang Sudah Selesai (Mahasiswa 1)

1. Authentication:

Login & Register menggunakan Email/Password.

- Validasi form sudah aktif.

2. User Roles (Peran):

- Saat user mendaftar, otomatis tercatat di Firestore `users` dengan role: `'warga'`.
- Untuk membuat Admin, ubah field `role` menjadi `'admin'` secara manual lewat Firebase Console.

3. Session Management:

- User tidak perlu login ulang jika menutup aplikasi (Auto Login).
- Logika ini ada di `main.dart` dan `auth_provider.dart`.

4. Image Upload Service:

- Fungsi upload ke ImgBB sudah dites dan sukses.

---

## 📝 4. Panduan Pengerjaan Selanjutnya

👤 **Untuk Mahasiswa 2 (Input Laporan)**
**Fokus File:** `lib/screens/report/add_report_screen.dart`

**Langkah Kerja:**

1. Buat Form Input (Judul, Deskripsi).
2. Gunakan `image_picker` untuk ambil foto.
3. **PENTING:** Untuk upload foto, panggil service yang sudah dibuat:

```Dart
// Contoh cara panggil service upload
ImgBBService().uploadImage(fileGambar);
```

4. Gunakan `geolocator` untuk ambil koordinat saat ini.
5. Simpan semua data tersebut ke Firestore collection: `reports`.

### 📊 Untuk Mahasiswa 3 (Dashboard)

**Fokus File:** `lib/screens/dashboard/dashboard_screen.dart`

**Langkah Kerja:**

1. Hapus kode dummy di file tersebut.
2. Gunakan StreamBuilder untuk mengambil data dari Firestore collection reports.
3. Tampilkan data dalam bentuk List/Grid Card.
4. Cek Role User: Jika ingin membedakan tampilan Admin/Warga, panggil fungsi ini:

```Dart

final role = await ref.read(authProvider).getUserRole();
if (role == 'admin') { ... }
```

### 🔍 Untuk Mahasiswa 4 (Detail & Edit)

**Fokus File:** `lib/screens/report/detail_report_screen.dart`

**Langkah Kerja:**

1. Terima data (ReportModel) yang dikirim dari Dashboard.
2. Tampilkan Detail, Foto (Full Screen), dan Peta Lokasi.
3. Buat tombol Hapus/Edit jika status laporan masih 'pending' dan user yang login adalah pembuat laporan tersebut (cek uid).

---

## ⚠️ 5. Catatan Penting (Troubleshooting)

1. **Error "Target URI doesn't exist":** Coba jalankan `flutter pub get` di terminal.
2. **Error Build Android:** Coba jalankan `flutter clean` lalu `flutter run`.
3. **API Key:** Jangan tulis API Key langsung di dalam file screen. Masukkan ke `lib/core/constants/app_strings.dart`.
4. **Database:** Jangan ubah struktur collection `users` sembarangan karena akan merusak fitur Login.
