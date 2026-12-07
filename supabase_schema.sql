-- ============================================
-- TEMUDOK - Database Schema untuk PostgreSQL (Supabase)
-- ============================================

-- 1. Tabel profil user (otomatis linked ke auth.users)
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  email TEXT NOT NULL,
  photo_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Tabel poli
CREATE TABLE public.poli (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  icon_name TEXT,
  image_asset TEXT,
  active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Tabel dokter
CREATE TABLE public.doctors (
  id SERIAL PRIMARY KEY,
  poli_id INTEGER REFERENCES public.poli(id),
  name TEXT NOT NULL,
  specialization TEXT NOT NULL,
  photo_asset TEXT,
  schedule_summary TEXT,
  rating NUMERIC(2,1) DEFAULT 0.0,
  price INTEGER DEFAULT 0,
  active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Tabel booking
CREATE TABLE public.bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  booking_code TEXT NOT NULL,
  doctor_id INTEGER REFERENCES public.doctors(id),
  doctor_name TEXT NOT NULL,
  poli_name TEXT NOT NULL,
  date DATE NOT NULL,
  time TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'waiting_confirmation',
  complaint TEXT,
  price INTEGER DEFAULT 0,
  booking_fee INTEGER DEFAULT 0,
  paid_amount INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. Row-Level Security (data terpisah per user)
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "User hanya lihat booking sendiri"
  ON public.bookings
  FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "User hanya insert booking sendiri"
  ON public.bookings
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "User hanya update booking sendiri"
  ON public.bookings
  FOR UPDATE
  USING (auth.uid() = user_id);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "User lihat profil sendiri"
  ON public.profiles
  FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "User update profil sendiri"
  ON public.profiles
  FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "User insert profil sendiri"
  ON public.profiles
  FOR INSERT
  WITH CHECK (auth.uid() = id);

-- 6. Trigger: auto-create profile saat user register
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, name, phone, email)
  VALUES (NEW.id, NEW.raw_user_meta_data->>'name', NEW.raw_user_meta_data->>'phone', NEW.email);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

-- 7. Seed data poli & dokter (opsional)
INSERT INTO public.poli (name, description, icon_name, image_asset) VALUES
  ('Poli Umum', 'Layanan kesehatan dasar dan konsultasi pencegahan penyakit.', 'stethoscope', 'assets/images/poli_umum.jpg'),
  ('Poli Gigi', 'Pemeriksaan rutin, pembersihan karang, dan perawatan gigi estetika.', 'dentistry', 'assets/images/poli_gigi.jpg'),
  ('Poli Anak', 'Konsultasi tumbuh kembang, imunisasi, dan perawatan pediatrik.', 'child_care', 'assets/images/poli_anak.jpg'),
  ('Poli Penyakit Dalam', 'Diagnosis dan pengobatan penyakit organ dalam dewasa.', 'monitor_heart', 'assets/images/poli_penyakit_dalam.webp'),
  ('Poli Mata', 'Pemeriksaan kesehatan mata dan gangguan penglihatan.', 'visibility', 'assets/images/poli_mata.avif');

INSERT INTO public.doctors (poli_id, name, specialization, photo_asset, schedule_summary, rating, price) VALUES
  (1, 'dr. Andi Wijaya', 'Dokter Umum', 'assets/images/dokter_andi_wijaya.png', 'Senin–Jumat, 08:00–14:00', 4.8, 120000),
  (1, 'dr. Siti Rahayu', 'Dokter Umum', 'assets/images/dokter_siti_rahayu.jpg', 'Senin–Jumat, 15:00–20:00', 4.7, 120000),
  (2, 'drg. Budi Santoso', 'Dokter Gigi', 'assets/images/dokter_budi_santoso.jpg', 'Selasa & Kamis, 09:00–16:00', 4.9, 200000),
  (3, 'dr. Dewi Lestari, Sp.A', 'Dokter Anak', 'assets/images/dokter_dewi_lestari.jpg', 'Senin–Rabu, 08:00–14:00', 4.9, 250000),
  (4, 'dr. Eko Prasetyo, Sp.PD', 'Spesialis Penyakit Dalam', 'assets/images/dokter_eko_prasetyo.avif', 'Jumat, 08:00–12:00', 4.6, 300000),
  (5, 'dr. Farida Nuraini, Sp.M', 'Spesialis Mata', 'assets/images/dokter_farida_nuraini.jpg', 'Senin & Kamis, 10:00–15:00', 4.8, 280000);
