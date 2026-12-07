# System Design: Aplikasi Booking Dokter (Flutter)

## 1. Ringkasan Produk

Aplikasi mobile untuk memesan jadwal konsultasi dokter (offline di klinik/RS maupun online via chat/video call), dengan dua sisi pengguna utama:

- **Pasien (Patient App)** — cari dokter, lihat jadwal, booking, bayar, konsultasi, rekam medis.
- **Dokter/Admin Klinik (Provider App atau Web Dashboard)** — kelola jadwal, konfirmasi booking, konsultasi, rekam medis pasien.

Dokumen ini fokus pada arsitektur **Patient App** berbasis Flutter, dengan catatan integrasi ke sisi provider/backend.

---

## 2. Tujuan & Batasan (Scope)

**In-scope (MVP):**
- Registrasi/login (email, no. HP OTP, Google/Apple sign-in)
- Cari & filter dokter (spesialisasi, lokasi, rating, harga)
- Lihat profil dokter & jadwal praktik
- Booking janji temu (tatap muka & telekonsultasi)
- Pembayaran (payment gateway)
- Notifikasi (reminder, status booking)
- Riwayat konsultasi & rekam medis dasar
- Chat/video call dengan dokter (telekonsultasi)
- Rating & review dokter

**Out-of-scope (fase berikutnya):**
- E-prescription terintegrasi apotek
- Asuransi/klaim BPJS otomatis
- AI symptom checker

---

## 3. Arsitektur Tingkat Tinggi

```
┌─────────────────────────────────────────────────────────────┐
│                        MOBILE APP (Flutter)                   │
│  ┌───────────┐  ┌───────────┐  ┌───────────┐  ┌────────────┐ │
│  │ Presentation│ │  Domain   │  │   Data    │  │  Core/Util │ │
│  │  (UI/Widgets)│ │(UseCases)│  │(Repo/API) │  │            │ │
│  └───────────┘  └───────────┘  └───────────┘  └────────────┘ │
└───────────────────────────┬───────────────────────────────────┘
                             │ HTTPS (REST/GraphQL) + WebSocket
                             ▼
┌─────────────────────────────────────────────────────────────┐
│                        API GATEWAY                            │
└───────────────────────────┬───────────────────────────────────┘
                             ▼
┌───────────────┬───────────────┬───────────────┬───────────────┐
│  Auth Service  │ Booking Service│ Payment Service│  Chat/Call    │
│                │                │  (Midtrans/    │  Service      │
│                │                │   Xendit)      │ (Agora/Twilio)│
├────────────────┼────────────────┼────────────────┼──────────────┤
│  Doctor Service│ Notification   │ Medical Record │  Review       │
│                │  Service (FCM) │  Service        │  Service      │
└───────────────┴───────────────┴───────────────┴───────────────┘
                             │
                             ▼
                 ┌───────────────────────┐
                 │   Database Layer       │
                 │ PostgreSQL / MongoDB    │
                 │   + Redis (cache)       │
                 └───────────────────────┘
```

Backend disarankan **microservices** atau **modular monolith** tergantung ukuran tim (untuk MVP, modular monolith lebih cepat dan cukup).

---

## 4. Tech Stack

### 4.1 Mobile (Flutter)
| Kebutuhan | Pilihan |
|---|---|
| Bahasa | Dart |
| State Management | Riverpod (atau Bloc, sesuai preferensi tim) |
| Routing | go_router |
| Networking | dio + retrofit (atau chopper) |
| Local Storage | Hive / drift (SQLite) untuk cache offline |
| Secure Storage | flutter_secure_storage (token, data sensitif) |
| Dependency Injection | riverpod / get_it |
| Push Notification | firebase_messaging |
| Realtime Chat | websocket_channel / socket_io_client |
| Video Call | agora_rtc_engine atau Twilio Video SDK |
| Payment | midtrans/xendit SDK Flutter |
| Maps | google_maps_flutter (cari klinik terdekat) |
| Image handling | cached_network_image, image_picker |
| Testing | flutter_test, mocktail, integration_test |
| CI/CD | Codemagic / GitHub Actions + Fastlane |

### 4.2 Backend (disarankan)
| Kebutuhan | Pilihan |
|---|---|
| Framework | Node.js (NestJS) / Go (Fiber) / Laravel |
| Database | PostgreSQL (data relasional: user, booking, jadwal) |
| Cache | Redis |
| Object Storage | AWS S3 / Cloudflare R2 (foto profil, dokumen medis) |
| Payment Gateway | Midtrans / Xendit |
| Notifikasi | Firebase Cloud Messaging |
| Video Call | Agora / Twilio Video |
| Search | Elasticsearch (opsional, untuk pencarian dokter yang kompleks) |

---

## 5. Struktur Folder Flutter (Clean Architecture)

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   ├── theme/
│   ├── network/          # dio client, interceptors
│   ├── router/           # go_router config
│   ├── error/            # failure & exception handling
│   └── utils/
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   ├── models/
│   │   │   └── repositories/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   ├── repositories/
│   │   │   └── usecases/
│   │   └── presentation/
│   │       ├── providers/   # riverpod
│   │       ├── screens/
│   │       └── widgets/
│   ├── main_nav/            # shell/scaffold bottom navigation (4 tab)
│   │   └── presentation/
│   │       ├── screens/main_nav_screen.dart
│   │       └── widgets/bottom_nav_bar.dart
│   ├── home/                # tab 1: Beranda
│   ├── doctor_search/
│   ├── doctor_detail/
│   ├── booking/             # tab 2: Booking
│   ├── payment/
│   ├── consultation/        # chat & video call
│   ├── history/             # tab 3: Riwayat
│   ├── medical_record/
│   ├── notification/
│   └── profile/             # tab 4: Profil
└── shared/
    ├── widgets/
    └── models/
```

---

## 5.1 Struktur Navigasi Utama (Bottom Navigation Bar — 4 Tab)

App menggunakan **shell route** (`StatefulShellRoute` di go_router) agar state tiap tab tetap terjaga saat berpindah-pindah (indexed stack), bukan rebuild penuh.

| # | Tab | Icon (contoh) | Route | Isi Halaman |
|---|---|---|---|---|
| 1 | **Beranda** | `home` | `/home` | Banner promo, kategori spesialisasi, dokter rekomendasi/populer, akses cepat "Cari Dokter", artikel kesehatan (opsional) |
| 2 | **Booking** | `calendar_check` | `/booking` | Daftar booking aktif (upcoming): status `pending_payment`, `confirmed`, `ongoing` — tombol reschedule/batalkan, tombol "Mulai Konsultasi" saat jadwal tiba |
| 3 | **Riwayat** | `history` | `/history` | Booking yang sudah `completed`/`cancelled`, filter by tanggal/dokter, akses ke rekam medis & resep per sesi, tombol beri rating |
| 4 | **Profil** | `user` | `/profile` | Data diri, ubah password, metode pembayaran tersimpan, notifikasi settings, bahasa, bantuan/FAQ, logout |

**Contoh setup go_router (ringkas):**

```dart
StatefulShellRoute.indexedStack(
  builder: (context, state, navigationShell) =>
      MainNavScreen(navigationShell: navigationShell),
  branches: [
    StatefulShellBranch(routes: [
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    ]),
    StatefulShellBranch(routes: [
      GoRoute(path: '/booking', builder: (_, __) => const BookingListScreen()),
    ]),
    StatefulShellBranch(routes: [
      GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
    ]),
    StatefulShellBranch(routes: [
      GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
    ]),
  ],
)
```

**Catatan desain:**
- Tab **Booking** sebaiknya menampilkan badge angka jika ada booking yang butuh aksi (misal menunggu pembayaran).
- Tab **Riwayat** terpisah dari Booking agar pasien tidak bingung antara jadwal yang akan datang vs. yang sudah lewat — ini pola umum di app kesehatan (Halodoc/Alodokter juga memisahkan keduanya).
- Layar detail (doctor detail, chat, video call, payment) diakses via `push` dari salah satu tab, bukan menjadi tab tersendiri, agar bottom nav tetap terlihat konsisten di 4 halaman utama saja.
- State setiap tab (misal scroll position, filter yang dipilih) tetap tersimpan berkat `IndexedStack` bawaan `StatefulShellRoute`.

---

## 6. Fitur & User Flow Utama

### 6.1 Autentikasi
1. User daftar via email/no. HP → OTP verifikasi
2. Login → simpan JWT (access + refresh token) di secure storage
3. Auto-refresh token via dio interceptor

### 6.2 Cari & Booking Dokter
1. Home → cari dokter (filter: spesialisasi, lokasi, jadwal tersedia, harga, rating)
2. Detail dokter → pilih jenis konsultasi (tatap muka/online) → pilih slot waktu
3. Isi keluhan singkat (opsional) → konfirmasi booking
4. Redirect ke pembayaran → status booking: `pending_payment` → `confirmed`
5. Notifikasi push saat dokter konfirmasi/reminder H-1 & H-1 jam

### 6.3 Konsultasi
- **Tatap muka**: tampilkan detail lokasi + navigasi maps, check-in di klinik
- **Online**: chat room terbuka H-15 menit sebelum jadwal; video call via tombol "Mulai Konsultasi" saat waktunya tiba

### 6.4 Rekam Medis & Riwayat
- List riwayat konsultasi, hasil diagnosa (jika diinput dokter), resep (jika ada)
- Download/lihat sebagai PDF

### 6.5 Rating & Review
- Setelah konsultasi selesai, prompt untuk beri rating & ulasan dokter

---

## 7. Skema Data Utama (Simplified ERD)

```
User (Pasien)
├── id, name, email, phone, dob, gender, address
├── medical_history (alergi, riwayat penyakit)
└── has many → Bookings, Reviews

Doctor
├── id, name, specialization, str_number (no. izin praktik)
├── clinic_id, price_offline, price_online
├── rating_avg, bio, photo_url
└── has many → Schedules, Bookings, Reviews

Clinic
├── id, name, address, lat, long, phone

Schedule
├── id, doctor_id, day_of_week, start_time, end_time, slot_duration
└── quota per slot

Booking
├── id, user_id, doctor_id, schedule_slot, type (offline/online)
├── status (pending_payment, confirmed, ongoing, completed, cancelled)
├── payment_id, complaint_note
└── created_at, updated_at

Payment
├── id, booking_id, amount, method, status, gateway_ref

Consultation
├── id, booking_id, chat_log_ref, video_call_ref
├── diagnosis, prescription, notes (diisi dokter)

Review
├── id, booking_id, user_id, doctor_id, rating, comment
```

---

## 8. API Design (Contoh Endpoint REST)

```
POST   /auth/register
POST   /auth/login
POST   /auth/otp/verify
POST   /auth/refresh-token

GET    /doctors?specialization=&location=&date=
GET    /doctors/{id}
GET    /doctors/{id}/schedules?date=

POST   /bookings
GET    /bookings/{id}
GET    /bookings/me?status=
PATCH  /bookings/{id}/cancel

POST   /payments/{bookingId}/checkout
POST   /payments/webhook            # callback dari payment gateway

GET    /consultations/{bookingId}
POST   /consultations/{bookingId}/messages
POST   /consultations/{bookingId}/video-token

GET    /medical-records/me
POST   /reviews
```

**Realtime (WebSocket):**
- `chat:{bookingId}` — channel chat per booking
- `notification:{userId}` — push notifikasi status booking

---

## 9. State Management Pattern (Riverpod, contoh Booking)

```
BookingState
├── AsyncValue<Booking>  # loading/data/error

BookingNotifier (StateNotifier / AsyncNotifier)
├── createBooking(doctorId, slotId, type)
├── cancelBooking(bookingId)
├── fetchMyBookings(status)

Providers:
├── bookingRepositoryProvider (data layer)
├── bookingListProvider (FutureProvider - riwayat booking)
├── selectedSlotProvider (state sederhana untuk UI booking)
```

Prinsip: **UI hanya bergantung pada provider (Domain layer), tidak langsung memanggil API/Data layer.**

---

## 10. Keamanan (Security)

- Semua komunikasi via HTTPS + certificate pinning
- Token JWT (access token short-lived ~15 menit, refresh token disimpan di secure storage)
- Data medis sensitif dienkripsi at-rest di server (relevan untuk kepatuhan UU PDP)
- Validasi input di client & server (jangan andalkan client saja)
- Rate limiting di API gateway (cegah brute force OTP/login)
- Biometric lock opsional (local_auth) untuk buka app/lihat rekam medis
- Video call token bersifat sementara & scoped per sesi (Agora/Twilio token auth)

---

## 11. Notifikasi & Reminder

| Event | Channel |
|---|---|
| Booking dikonfirmasi | Push + in-app |
| Reminder H-1 | Push |
| Reminder H-1 jam / H-15 menit (online) | Push + local notification |
| Pembayaran berhasil/gagal | Push |
| Chat baru dari dokter | Push (jika app di background) |
| Hasil konsultasi/resep tersedia | Push |

Gunakan **flutter_local_notifications** untuk reminder terjadwal di device, dan **FCM** untuk push dari server.

---

## 12. Offline & Caching Strategy

- Cache data dokter/jadwal yang sering diakses via Hive (TTL beberapa menit)
- Booking & riwayat konsultasi disimpan cache lokal untuk quick-load, sync ulang saat online
- Gunakan `connectivity_plus` untuk deteksi status jaringan & tampilkan banner "offline"

---

## 13. Testing Strategy

| Level | Tools | Cakupan |
|---|---|---|
| Unit test | flutter_test, mocktail | UseCases, Repository, Notifier logic |
| Widget test | flutter_test | Komponen UI kritikal (form booking, kartu dokter) |
| Integration test | integration_test | Flow end-to-end: login → cari dokter → booking → bayar |
| Manual QA | — | Payment gateway sandbox, video call real device |

---

## 14. CI/CD Pipeline (Contoh)

```
1. Push ke branch → GitHub Actions
2. Lint & analyze (flutter analyze)
3. Run unit & widget tests
4. Build APK/IPA (Codemagic/Fastlane)
5. Deploy ke Firebase App Distribution (staging)
6. Manual approval → deploy ke Play Store/App Store (production)
```

---

## 15. Milestone Pengembangan (Contoh Roadmap)

| Fase | Fitur |
|---|---|
| Sprint 1-2 | Setup project, auth, arsitektur dasar |
| Sprint 3-4 | Cari dokter, detail dokter, jadwal |
| Sprint 5-6 | Booking flow + payment gateway |
| Sprint 7-8 | Notifikasi, riwayat booking |
| Sprint 9-10 | Chat & video call (telekonsultasi) |
| Sprint 11 | Rekam medis, rating/review |
| Sprint 12 | QA, bug fixing, persiapan rilis |

---

## 16. Pertimbangan Non-Fungsional

- **Skalabilitas**: pisahkan payment & video call sebagai service independen (mudah scale terpisah)
- **Kepatuhan data medis**: ikuti UU Perlindungan Data Pribadi (PDP) Indonesia, terutama untuk data kesehatan
- **Ketersediaan**: payment webhook harus idempotent (hindari double booking/charge)
- **Localization**: siapkan i18n (Bahasa Indonesia default, siap tambah Inggris)
- **Aksesibilitas**: dukung font scaling, kontrol warna kontras cukup untuk pengguna lansia (target pasien beragam usia)

---

## 17. Catatan Tambahan

- Untuk MVP cepat, backend bisa pakai **Supabase/Firebase** dulu (auth + Firestore + Cloud Functions) sebelum migrasi ke custom backend saat skala membesar.
- Pastikan alur pembatalan & refund booking jelas dari awal — ini sering jadi sumber komplain di app kesehatan.
- Video call & chat sebaiknya pakai vendor pihak ketiga (Agora/Twilio) di awal, jangan bangun sendiri.
