# Design System — Web Janji Dokter

Dokumen referensi desain untuk website booking janji temu dokter (patient-facing, publik). Gunakan sebagai acuan tunggal saat membangun halaman.

---

## 1. Ruang lingkup

Website ini untuk **pasien umum** yang ingin membuat janji temu dengan dokter secara online. Pasien **wajib register dan login terlebih dahulu** sebelum bisa booking — tidak ada jalur booking sebagai tamu. ("Tanpa login sistem internal klinik" di sini maksudnya akun pasien ini terpisah dari akun login petugas/dokter di sistem internal, bukan berarti pasien bebas booking tanpa akun.)

**Bukan cakupan proyek ini:** dashboard internal klinik, pendaftaran walk-in oleh petugas, rekam medis, transaksi pembayaran di lokasi — itu bagian dari sistem internal terpisah.

---

## 2. Alur pengguna

1. **Landing page** — pasien lihat info klinik, poli yang tersedia, tombol "Buat janji"
2. **Wajib login** — tombol "Buat janji" selalu cek status login lebih dulu. Belum login → **wajib** ke halaman **Register** (kalau belum punya akun) atau **Login** (lihat section 2a); tidak ada opsi "lewati" atau "booking sebagai tamu". Sudah login → langsung lanjut ke langkah 3.
3. **Pilih poli** — pasien pilih jenis layanan (Poli Umum, Gigi, Anak, dll)
4. **Pilih dokter** — sistem tampilkan dokter yang tersedia di poli tersebut, dengan foto, nama, dan jadwal praktik
5. **Pilih tanggal & jam** — kalender sederhana menampilkan slot yang masih tersedia (slot penuh otomatis disable)
6. **Isi data pasien** — nama, no. HP/email sudah auto-terisi dari akun yang login, tinggal isi keluhan singkat (opsional)
7. **Konfirmasi** — ringkasan janji temu (dokter, poli, tanggal, jam) sebelum submit final
8. **Halaman sukses** — nomor booking, ringkasan janji, tombol "Tambah ke kalender" dan opsi kirim konfirmasi via WhatsApp/email
9. **Riwayat janji temu** — pasien login bisa lihat semua booking miliknya (akan datang, selesai, dibatalkan) dan batalkan janji langsung dari sini — menggantikan halaman `/cek-janji` yang sebelumnya pakai nomor HP manual

```
Landing
   ↓
Sudah login? ──tidak──→ Login / Register / Lupa password
   │ ya                          │
   ↓ ←────────────────────────────
Pilih poli
   ↓
Pilih dokter
   ↓
Pilih tanggal & jam (slot tersedia)
   ↓
Isi data pasien (auto-fill dari akun)
   ↓
Konfirmasi
   ↓
Sukses (nomor booking)
```

---

## 2a. Halaman autentikasi

### Register
- Field: nama, no. HP, email, password, konfirmasi password
- Validasi inline: format email, no. HP, kekuatan password minimal (misal 8 karakter)
- Setelah submit: kirim kode OTP/link verifikasi ke email atau WhatsApp — akun berstatus "belum terverifikasi" sampai dikonfirmasi
- Link "Sudah punya akun? Masuk" ke halaman Login

### Login
- Field: email/no. HP, password
- Toggle show/hide password (ikon mata)
- Link "Lupa password?" rata kanan di bawah field password
- Link "Belum punya akun? Daftar" di bawah tombol submit
- Tombol "Masuk" full width, warna primary

### Lupa password
- **Step 1:** input email/no. HP terdaftar → kirim link/kode reset
- **Step 2:** halaman input kode OTP (kalau pakai OTP) atau langsung link dari email membuka form reset
- **Step 3:** form password baru + konfirmasi password baru
- **Step 4:** pesan sukses + redirect ke Login

### Verifikasi akun (setelah register)
- Halaman "Cek email/HP kamu" dengan kolom input kode OTP 6 digit, tombol "Kirim ulang kode" (dengan cooldown timer, misal 60 detik)

---

## 3. Warna

| Token | Hex | Penggunaan |
|---|---|---|
| `primary` (teal) | `#0F6E56` | Tombol utama, langkah aktif di stepper, aksen |
| `primary-light` | `#E1F5EE` | Background badge/slot terpilih |
| `secondary` (blue) | `#185FA5` | Info sekunder, link |
| `success` (green) | `#3B6D11` | Slot tersedia, status konfirmasi berhasil |
| `success-light` | `#EAF3DE` | Background slot tersedia |
| `warning` (amber) | `#854F0B` | Slot hampir penuh (sisa 1-2) |
| `danger` (red) | `#A32D2D` | Slot penuh/tidak tersedia, error validasi |
| `neutral-text-primary` | gelap | Teks utama |
| `neutral-text-secondary` | abu-abu sedang | Label, deskripsi |
| `neutral-text-muted` | abu-abu terang | Placeholder, teks nonaktif |
| `border` | abu-abu tipis | Pemisah elemen |
| `surface` | putih | Background card |
| `page-bg` | off-white | Background halaman |

---

## 4. Tipografi

- Font sans-serif standar (Inter/Public Sans atau sejenis)
- Sentence case di semua tempat, tidak ada ALL CAPS
- Hanya 2 weight: 400 (regular) dan 500 (medium)

| Elemen | Ukuran | Weight |
|---|---|---|
| Judul halaman | 22-24px | 500 |
| Judul section | 18px | 500 |
| Nama dokter / judul card | 16px | 500 |
| Body / teks form | 14-16px | 400 |
| Label input | 13px | 400 |
| Caption / muted | 12px | 400 |

---

## 5. Layout & spacing

- Radius: 8px untuk input/tombol, 12px untuk card
- Border 1px solid sebagai pemisah, tidak pakai drop shadow berlebihan
- Lebar konten maksimal ~480-600px, center di layar besar (ini web publik yang sering diakses dari HP)
- Mobile-first — desain dari lebar sempit dulu, baru sesuaikan ke desktop
- Spacing antar section: 24px

---

## 6. Komponen kunci

### Stepper / indikator progres
- Tampilkan langkah 1-5 (Poli → Dokter → Jadwal → Data → Konfirmasi) di bagian atas
- Langkah aktif: warna primary, langkah selesai: centang hijau, langkah belum sampai: abu-abu
- Di mobile, cukup tampilkan progress bar sederhana + label "Langkah 2 dari 5", bukan semua step ditampilkan penuh

### Kartu dokter
- Foto/avatar inisial bulat, nama dokter, spesialisasi/poli, jadwal praktik singkat
- Tombol "Pilih" di kartu

### Kalender & slot jam
- Kalender tampilkan tanggal yang tersedia (tanggal tanpa jadwal dokter otomatis disable/redup)
- Slot jam ditampilkan sebagai grid tombol kecil, dengan 3 status visual:
  - **Tersedia** — border hijau, bisa diklik
  - **Hampir penuh** — border amber, masih bisa diklik
  - **Penuh** — abu-abu, redup, tidak bisa diklik

### Form data pasien
- Input dengan label jelas, validasi inline (nomor HP format Indonesia, dll)
- Untuk pasien lama: field "Cari dengan nomor HP" di atas form, auto-fill kalau ditemukan

### Ringkasan konfirmasi
- Card ringkas: dokter, poli, tanggal, jam, nama pasien — semua dari langkah sebelumnya, read-only
- Tombol "Konfirmasi janji temu" full width, warna primary

### Halaman sukses
- Ikon centang besar warna hijau
- Nomor booking ditonjolkan (font besar, mudah di-screenshot)
- Tombol sekunder: "Tambah ke kalender", "Kirim ke WhatsApp"

### Form autentikasi (login/register/reset password)
- Input dengan ikon prefix (email, gembok) sama seperti pola form lain
- Password field selalu punya toggle show/hide (ikon mata, suffix kanan)
- Pesan error validasi muncul di bawah field terkait, warna `danger`, bukan alert besar di atas form
- Tombol submit full width, warna primary, state "Memproses..." + disabled saat loading
- Link sekunder (Lupa password, Daftar, Masuk) selalu underline atau warna `secondary`, jangan disamakan gaya dengan tombol utama

---

## 7. Validasi & edge case yang perlu ditangani UI

- Slot yang baru saja terisi orang lain saat pasien masih di form → tampilkan pesan jelas saat submit gagal ("Slot ini baru saja terisi, pilih jam lain") dan kembalikan ke halaman pilih jadwal
- Dokter cuti mendadak → tandai jadwalnya nonaktif, jangan biarkan pasien tetap bisa booking
- Nomor HP sudah pernah booking di jam yang sama → cegah double booking dengan pesan yang jelas
- Koneksi lambat saat submit → tombol berubah jadi state "Memproses..." dan disabled sementara, supaya tidak ter-klik dua kali

---

## 8. Aksesibilitas & responsif

- Semua tombol/input punya visible focus state
- Target sentuh (tombol, slot jam) minimal 40x40px di mobile
- Kontras teks minimal WCAG AA
- Status slot tidak hanya mengandalkan warna — sertakan juga label teks ("Tersedia"/"Penuh") untuk pengguna dengan buta warna
