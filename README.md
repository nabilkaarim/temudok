# TemuDokter — Aplikasi Booking Dokter

Aplikasi mobile berbasis **Flutter** untuk pemesanan jadwal dokter di Klinik Sehat. Pengguna dapat mencari poli dan dokter, memilih jadwal, mengisi data pasien, membayar biaya booking, lalu memantau status janji temu. Autentikasi, profil, dan data booking disimpan di **Supabase** (PostgreSQL + Auth).

> Proyek ini merupakan prototipe aplikasi tugas kuliah. Sebagian data (poli, dokter, slot jadwal) masih menggunakan data contoh lokal, sementara autentikasi dan booking sudah terhubung ke Supabase.

---

## Fitur

### Autentikasi
- Registrasi akun (nama, nomor telepon, email, password)
- Login dengan email dan password
- Lupa password melalui email reset
- Sesi login persisten (Supabase session)
- Logout

### Booking dokter (6 langkah)
1. **Pilih poli** — Umum, Gigi, Anak, Penyakit Dalam, Mata
2. **Pilih dokter** — daftar dokter per poli beserta tarif dan rating
3. **Pilih jadwal** — kalender + slot jam praktik
4. **Data pasien** — nama, keluhan, tipe kunjungan
5. **Konfirmasi** — ringkasan jadwal dan biaya
6. **Pembayaran** — bayar biaya booking, lalu dapat kode booking

### Riwayat janji temu
- Daftar booking aktif dan selesai
- Detail booking
- Batalkan booking
- Konfirmasi kehadiran pemeriksaan
- Pelunasan biaya pemeriksaan

### Profil
- Lihat dan ubah nama serta foto profil
- Logout

### Admin (khusus pengelola)
- Daftar dokter (data dari tabel `doctors`)
- Tambah dan ubah data dokter

### Desain UI
Mockup HTML dari setiap layar tersedia di folder [`stitch_markdown_based_ui_design/`](stitch_markdown_based_ui_design/) sebagai referensi desain.

---

## Tech Stack

| Kategori | Teknologi |
| --- | --- |
| Framework | Flutter (Dart SDK `>=3.0.0 <4.0.0`) |
| State management | Riverpod (`flutter_riverpod`, `StateNotifier`) |
| Routing | `go_router` dengan `StatefulShellRoute` (bottom navigation) |
| Backend | Supabase (PostgreSQL, Auth, Row-Level Security) |
| Local storage | Hive |
| HTTP client | Dio + Retrofit |
| Notifikasi | Firebase Messaging, Flutter Local Notifications* |
| UI | Material 3, Cached Network Image, Shimmer, Table Calendar, Flutter SVG |
| Utilitas | Equatable, Freezed/JSON annotations, Logger, Connectivity Plus |

\* Dependensi Firebase sudah dideklarasikan di `pubspec.yaml`, tetapi konfigurasi proyek Firebase (`google-services.json` / `firebase_options.dart`) belum disertakan.

---

## Struktur Proyek

```
lib/
├── main.dart                  # Entry point: init Supabase & Hive
├── app.dart                   # MaterialApp, tema, lokalisasi (id_ID)
├── core/
│   ├── constants/             # Konstanta API & aplikasi
│   ├── error/                 # Failure types
│   ├── network/               # Supabase client, Dio client, interceptor
│   ├── router/                # Konfigurasi go_router
│   ├── theme/                 # Warna & tema Material 3
│   └── utils/                 # Result, validators, extensions
├── features/
│   ├── auth/                  # data → domain → presentation
│   ├── booking/               # Alur booking (poli → dokter → jadwal → bayar)
│   ├── history/               # Riwayat, detail, pembayaran penuh
│   ├── home/                  # Beranda
│   ├── main_nav/              # Shell bottom navigation
│   ├── profile/               # Profil & edit profil
│   └── admin/                 # Kelola dokter
└── shared/
    ├── data/                  # Data contoh (mock)
    ├── models/                # Booking, Doctor, Patient, Poli, ScheduleSlot
    └── widgets/               # Komponen UI reusable
```

Arsitektur per fitur mengikuti pola **clean architecture sederhana**: `data` (datasource & repository), `domain` (entity & kontrak repository), dan `presentation` (screen & provider Riverpod).

---

## Skema Database

Definisi lengkap ada di [`supabase_schema.sql`](supabase_schema.sql).

| Tabel | Keterangan |
| --- | --- |
| `profiles` | Profil pengguna, terhubung otomatis ke `auth.users` lewat trigger `handle_new_user` |
| `poli` | Daftar poliklinik |
| `doctors` | Data dokter, tarif, rating, dan ringkasan jadwal |
| `bookings` | Janji temu: kode booking, jadwal, status, biaya, dan jumlah terbayar |

Row-Level Security (RLS) aktif pada `profiles` dan `bookings` sehingga pengguna hanya dapat melihat dan mengubah datanya sendiri. File SQL juga menyertakan seed data poli dan dokter.

**Status booking:** `pendingPayment`, `waitingConfirmation`, `confirmed`, `ongoing`, `completed`, `cancelled`.

---

## Memulai

### Prasyarat
- Flutter SDK (stable) dengan Dart `>= 3.0.0`
- Android Studio / VS Code dengan plugin Flutter
- Akun [Supabase](https://supabase.com) (gratis)

### 1. Clone repositori
```bash
git clone https://github.com/nabilkaarim/temudok.git
cd temudok
```

### 2. Ambil dependensi
```bash
flutter pub get
```

### 3. Siapkan Supabase
1. Buat project baru di [dashboard Supabase](https://supabase.com/dashboard).
2. Buka **SQL Editor**, tempel isi `supabase_schema.sql`, lalu jalankan.
3. Salin **Project URL** dan **anon/public key** dari menu *Project Settings → API*.

### 4. Hubungkan aplikasi ke Supabase
Edit `lib/main.dart` dan ganti URL serta anon key:

```dart
await Supabase.initialize(
  url: 'https://<project-ref>.supabase.co',
  anonKey: '<anon-key>',
);
```

> Untuk pengembangan cepat, matikan **Auth → Providers → Email → Confirm email** agar pengguna baru bisa langsung login tanpa klik tautan konfirmasi.

### 5. Jalankan aplikasi
```bash
flutter run                 # perangkat default
flutter run -d chrome       # web
flutter run -d linux        # desktop Linux
```

---

## Routing

| Route | Layar |
| --- | --- |
| `/splash` | Splash & cek sesi |
| `/login`, `/register` | Login & registrasi |
| `/verifikasi` | Verifikasi OTP |
| `/lupa-password`, `/reset-password` | Lupa & reset password |
| `/home` | Beranda |
| `/booking` | Alur booking (poli → dokter → jadwal → data → konfirmasi → pembayaran → sukses) |
| `/history` | Riwayat booking |
| `/profile` | Profil & edit profil |
| `/admin/doctors` | Kelola dokter (admin) |

---

## Testing

```bash
flutter test
```

Smoke test di `test/widget_test.dart` memastikan aplikasi dapat dirender dari splash hingga halaman login.

---

## Catatan Implementasi

- **Sumber data:** autentikasi, profil, riwayat booking, dan daftar dokter (admin) memakai Supabase. Alur booking masih menggunakan data contoh dari `lib/shared/data/mock_data.dart` untuk poli, dokter, dan slot jadwal.
- **Role pengguna:** kolom `role` dibaca dengan nilai default `patient`. Skema saat ini belum menyertakan kolom `role`, sehingga pembatasan akses admin belum diterapkan di level database.
- **Login:** form menerima "Email atau No. HP", tetapi Supabase hanya mengautentikasi dengan email.
- **Reset password & OTP:** halaman OTP/verifikasi tersedia di UI, tetapi alur Supabase menggunakan tautan konfirmasi/reset melalui email.
- **Firebase:** dependensi terpasang namun belum dikonfigurasi, sehingga fitur push notification belum aktif.

---

## Keamanan

- `anon key` Supabase bersifat publik dan aman dipakai di sisi klien selama RLS aktif — **jangan pernah** menaruh `service_role key` di aplikasi.
- Untuk produksi, pindahkan URL dan key keluar dari source code, misalnya memakai `--dart-define`:

```bash
flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
            --dart-define=SUPABASE_ANON_KEY=eyJ...
```

---

## Lisensi

Proyek ini dibuat untuk keperluan pembelajaran dan tidak dimaksudkan untuk penggunaan produksi.
