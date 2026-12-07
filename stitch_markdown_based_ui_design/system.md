# System — Web Janji Dokter

Dokumen teknis pelengkap `design.md`. Berisi struktur data, halaman/route, dan aturan bisnis yang jadi acuan saat implementasi. `design.md` menjawab "tampilannya seperti apa", dokumen ini menjawab "datanya mengalir bagaimana".

---

## 1. Ringkasan sistem

Website publik single-flow untuk booking janji temu dokter. Tidak ada sistem login untuk pasien — identifikasi pasien cukup pakai nomor HP. Tidak terhubung ke sistem internal klinik (dashboard petugas/dokter) di tahap awal; integrasi itu ditandai sebagai catatan terpisah di bagian bawah.

**Actor:**
- **Pasien** — wajib punya akun terdaftar (register + login) untuk bisa membuat janji temu. Tidak ada jalur booking sebagai tamu (guest checkout) — ini bukan opsional, berlaku di semua langkah booking.
- **Admin/Petugas** *(minimal, opsional di fase awal)* — hanya untuk kelola data dokter & jadwal lewat panel sederhana, bukan fokus utama dokumen ini

---

## 2. Halaman & route

| Route | Halaman | Deskripsi |
|---|---|---|
| `/` | Landing | Info klinik, poli tersedia, CTA "Buat janji" |
| `/register` | Register | Buat akun pasien baru |
| `/verifikasi` | Verifikasi akun | Input kode OTP setelah register |
| `/login` | Login | Masuk dengan email/HP + password |
| `/lupa-password` | Lupa password (step 1) | Input email/HP untuk kirim reset |
| `/reset-password?token=` | Reset password (step 2-3) | Input password baru |
| `/riwayat-janji` | Riwayat janji temu | List booking milik pasien yang login, ganti fungsi `/cek-janji` lama |
| `/booking/poli` | Pilih poli | List poli aktif — **butuh login** |
| `/booking/dokter?poli=` | Pilih dokter | List dokter di poli terpilih |
| `/booking/jadwal?dokter=` | Pilih tanggal & jam | Kalender + slot tersedia dokter terpilih |
| `/booking/data` | Isi data pasien | Nama/HP/email auto-terisi dari akun, tinggal isi keluhan |
| `/booking/konfirmasi` | Konfirmasi | Ringkasan sebelum submit final |
| `/booking/sukses?id=` | Sukses | Nomor booking + ringkasan |
| `/admin/*` *(opsional)* | Panel admin | Kelola dokter, poli, jadwal praktik |

Semua route `/booking/*` dan `/riwayat-janji` dilindungi auth middleware — redirect ke `/login` kalau belum ada sesi valid, dengan parameter `redirect_to` supaya setelah login pasien kembali ke langkah booking yang tadi sedang dikerjakan.

State booking (poli, dokter, tanggal, jam) disimpan di session/local state selama proses berjalan, baru ditulis ke database saat submit final di langkah konfirmasi — supaya slot tidak ke-lock cuma karena pasien iseng klik-klik tanpa selesai booking.

---

## 3. Struktur data

### `poli`
| Field | Tipe | Keterangan |
|---|---|---|
| `id` | uuid/int | primary key |
| `nama` | string | "Poli Umum", "Poli Gigi", dll |
| `deskripsi` | text | opsional, tampil di landing |
| `aktif` | boolean | untuk sembunyikan poli tanpa hapus data |

### `dokter`
| Field | Tipe | Keterangan |
|---|---|---|
| `id` | uuid/int | primary key |
| `nama` | string | |
| `poli_id` | fk → poli | satu dokter bisa punya banyak baris jadwal, tapi field ini untuk poli utama; kalau dokter praktik di >1 poli, pakai tabel relasi `dokter_poli` terpisah |
| `foto_url` | string | opsional |
| `aktif` | boolean | |

### `jadwal_praktik`
| Field | Tipe | Keterangan |
|---|---|---|
| `id` | uuid/int | primary key |
| `dokter_id` | fk → dokter | |
| `hari` | enum | Senin–Minggu, atau tanggal spesifik untuk jadwal non-rutin |
| `jam_mulai` | time | |
| `jam_selesai` | time | |
| `durasi_slot_menit` | int | misal 15/20/30 menit per slot, dipakai untuk generate slot otomatis |
| `kuota_per_slot` | int | default 1 (janji temu satu-satu), bisa >1 kalau klinik izinkan overbook per slot |

### `slot_booking` *(generated atau on-the-fly)*
Bisa berupa tabel fisik yang di-generate per hari, atau dihitung on-the-fly dari `jadwal_praktik` dikurangi `janji_temu` yang sudah ada. Kalau dihitung on-the-fly, cukup pastikan query slot terisi vs kapasitas cepat (index pada `dokter_id + tanggal`).

### `pasien`
| Field | Tipe | Keterangan |
|---|---|---|
| `id` | uuid/int | primary key |
| `nama` | string | |
| `no_hp` | string | unique |
| `email` | string | unique |
| `password_hash` | string | **jangan pernah simpan plain text** — pakai bcrypt/argon2 |
| `email_verified_at` | timestamp, nullable | null = belum verifikasi |
| `created_at` | timestamp | |

### `otp_code` *(untuk verifikasi register & reset password)*
| Field | Tipe | Keterangan |
|---|---|---|
| `id` | uuid/int | primary key |
| `pasien_id` | fk → pasien | |
| `kode` | string | 6 digit, hashed sebelum disimpan |
| `tipe` | enum | `verifikasi_akun` \| `reset_password` |
| `expired_at` | timestamp | biasanya 5-10 menit dari dibuat |
| `used_at` | timestamp, nullable | null = belum dipakai, cegah reuse kode |

### `session` / `refresh_token` *(tergantung metode auth yang dipilih)*
| Field | Tipe | Keterangan |
|---|---|---|
| `id` | uuid/int | primary key |
| `pasien_id` | fk → pasien | |
| `token_hash` | string | |
| `expired_at` | timestamp | |
| `user_agent` | string | opsional, untuk fitur "kelola perangkat login" |

### `janji_temu`
| Field | Tipe | Keterangan |
|---|---|---|
| `id` | uuid/int | primary key, jadi "nomor booking" yang ditampilkan ke pasien (format lebih pendek, misal `JD-20260703-014`) |
| `pasien_id` | fk → pasien | |
| `dokter_id` | fk → dokter | |
| `poli_id` | fk → poli | |
| `tanggal` | date | |
| `jam` | time | |
| `keluhan` | text | opsional |
| `status` | enum | `menunggu_konfirmasi` \| `terkonfirmasi` \| `dibatalkan` \| `selesai` |
| `created_at` | timestamp | |

---

## 4. Alur data per langkah

### Register → verifikasi
1. `POST /api/auth/register` — payload `{ nama, no_hp, email, password }`
2. Server cek `no_hp`/`email` belum terdaftar → buat baris `pasien` dengan `email_verified_at = null`, generate `otp_code` tipe `verifikasi_akun`, kirim via email/WhatsApp
3. Redirect ke `/verifikasi`
4. `POST /api/auth/verify` — payload `{ pasien_id, kode }` → kalau cocok dan belum expired, set `email_verified_at`, buat session, login otomatis
5. Tombol "Kirim ulang kode" → `POST /api/auth/resend-otp`, rate-limit (misal maks 3x per 15 menit) untuk cegah spam

### Login
1. `POST /api/auth/login` — payload `{ identifier (email/no_hp), password }`
2. Server cek password hash cocok dan `email_verified_at` tidak null → buat session/token
3. Kalau akun belum terverifikasi → tolak login, arahkan ulang ke alur verifikasi (bukan pesan error generik)

### Lupa password
1. `POST /api/auth/forgot-password` — payload `{ identifier }` → generate `otp_code` tipe `reset_password`, kirim link/kode
2. `POST /api/auth/reset-password` — payload `{ token/kode, password_baru }` → validasi kode belum expired & belum dipakai, update `password_hash`, invalidate semua session aktif pasien tersebut (paksa login ulang di semua perangkat demi keamanan)

### Booking (lanjutan, dengan auth)
3. **Pilih poli** → `GET /api/poli?aktif=true` *(butuh session valid)*
4. **Pilih dokter** → `GET /api/dokter?poli_id=`
5. **Pilih jadwal** → `GET /api/slot?dokter_id=&tanggal=`
6. **Isi data pasien** → nama/HP/email diambil dari `GET /api/auth/me` (data akun yang login), pasien cuma isi keluhan
7. **Konfirmasi & submit** → `POST /api/janji-temu`, `pasien_id` diambil dari session, bukan dari input form (cegah pasien booking atas nama akun lain)
8. **Sukses** → tampilkan nomor booking

---

## 5. Aturan bisnis (business rules)

**Auth:**
- Login wajib untuk semua route `/booking/*` dan `/riwayat-janji` — tidak ada mode tamu/guest di jalur mana pun, termasuk tidak ada tombol "lewati" di halaman login/register
- Password minimal 8 karakter, disimpan sebagai hash (bcrypt/argon2), tidak pernah di-log atau dikembalikan lewat API mana pun
- Kode OTP: 6 digit, expired 5-10 menit, sekali pakai (`used_at` diisi begitu berhasil dipakai)
- Rate-limit percobaan login (misal maks 5x gagal → lock sementara 15 menit) untuk cegah brute force
- Reset password memaksa logout dari semua sesi aktif akun tersebut
- `no_hp` dan `email` masing-masing unique di tabel `pasien` — tolak register kalau salah satu sudah dipakai, dengan pesan yang jelas ("Email ini sudah terdaftar, coba masuk atau lupa password")

**Booking:**

- Satu nomor HP tidak boleh punya 2 janji temu **aktif** (status `menunggu_konfirmasi`/`terkonfirmasi`) di **dokter dan jam yang sama** — cek saat submit
- Booking hanya bisa dibuat untuk **hari ini atau ke depan**, tidak untuk tanggal lampau
- Slot otomatis tidak tersedia kalau sudah lewat H-X jam dari sekarang (tentukan buffer minimal, misal tidak bisa booking kurang dari 1 jam sebelum jam praktik — sesuaikan kebijakan klinik)
- Dokter nonaktif atau cuti pada tanggal tertentu → jadwalnya tidak tampil sama sekali di langkah pilih jadwal (butuh mekanisme cuti/blokir tanggal di panel admin)
- Pembatalan janji temu (lewat `/cek-janji`) mengubah status jadi `dibatalkan`, bukan hapus data — supaya riwayat tetap ada
- Nomor booking harus **mudah diucapkan/ditulis pasien** kalau perlu konfirmasi manual ke resepsionis — hindari UUID panjang sebagai nomor yang ditampilkan, generate kode pendek terpisah

---

## 6. Notifikasi *(opsional, tapi disarankan)*

- Konfirmasi booking via WhatsApp (pakai API seperti WhatsApp Business API/Fonnte/dsb) atau email, dikirim async setelah `POST /api/janji-temu` sukses
- Reminder H-1 sebelum jadwal (butuh scheduled job/cron)
- Kalau dokter dibatalkan sistem (cuti mendadak), kirim notifikasi otomatis ke semua pasien yang sudah booking di jam itu

---

## 7. Catatan integrasi ke sistem internal klinik (kalau relevan)

Kalau ke depan website ini perlu terhubung ke sistem internal klinik (dashboard petugas/dokter di proyek sebelumnya):
- `janji_temu` yang `terkonfirmasi` idealnya otomatis muncul di antrian sistem internal pada hari-H (butuh API/webhook antar sistem, atau database yang sama)
- Perlu disepakati: apakah `dokter`, `poli`, `pasien` di sini pakai tabel yang **sama** dengan sistem internal, atau tabel terpisah yang di-sync — ini keputusan arsitektur penting yang sebaiknya ditentukan di awal, bukan belakangan, karena mempengaruhi struktur database di kedua sisi.

---

## 8. Tech stack (isi sesuai pilihan)

- **Frontend:** [ISI DI SINI — misal Next.js/React, atau HTML+JS biasa]
- **Backend/API:** [ISI DI SINI]
- **Database:** [ISI DI SINI — Postgres/MySQL disarankan untuk transaction/lock saat cek slot]
- **Notifikasi:** [ISI DI SINI kalau dipakai]
- **Hosting:** [ISI DI SINI]
