#!/usr/bin/env python3
"""TemuDok Presentation PDF — Clean Professional Design"""

import os, textwrap
from reportlab.lib.pagesizes import A4, landscape
from reportlab.lib.units import mm
from reportlab.lib.colors import HexColor, white, black, Color
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from PIL import Image as PILImage

BASE = os.path.dirname(os.path.abspath(__file__))
PW, PH = landscape(A4)  # 842 x 595

# ── Register fonts ─────────────────────────────────────────────────
pdfmetrics.registerFont(TTFont('DJV', '/usr/share/fonts/dejavu-sans-fonts/DejaVuSans.ttf'))
pdfmetrics.registerFont(TTFont('DJVB', '/usr/share/fonts/dejavu-sans-fonts/DejaVuSans-Bold.ttf'))

# ── Color palette ──────────────────────────────────────────────────
class C:
    primary    = HexColor("#06B6D4")
    primaryDk  = HexColor("#0891B2")
    primaryLt  = HexColor("#E0F7FA")
    secondary  = HexColor("#38BDF8")
    secLt      = HexColor("#BAE6FD")
    dark       = HexColor("#1E293B")
    gray       = HexColor("#64748B")
    grayLt     = HexColor("#94A3B8")
    bg         = HexColor("#F8FAFC")
    white      = HexColor("#FFFFFF")
    border     = HexColor("#E2E8F0")
    red        = HexColor("#EF4444")
    redBg      = HexColor("#FEF2F2")
    green      = HexColor("#22C55E")
    greenBg    = HexColor("#F0FDF4")
    yellow     = HexColor("#EAB308")
    yellowBg   = HexColor("#FEFCE8")
    purple     = HexColor("#A855F7")
    purpleBg   = HexColor("#FAF5FF")
    pink       = HexColor("#EC4899")
    pinkBg     = HexColor("#FDF2F8")
    orange     = HexColor("#F97316")
    orangeBg   = HexColor("#FFF7ED")

# ── Helper functions ───────────────────────────────────────────────
def safe_img(path):
    full = os.path.join(BASE, path) if not os.path.isabs(path) else path
    if os.path.exists(full):
        try:
            img = PILImage.open(full)
            img.verify()
            return full
        except:
            pass
    return None

def img(c, path, x, y, w, h):
    p = safe_img(path)
    if p:
        try:
            c.drawImage(p, x, y, w, h, preserveAspectRatio=True, anchor='c', mask='auto')
        except:
            pass

def rect(c, x, y, w, h, fill=None, stroke=None, sw=0.5, r=0):
    if fill:
        c.setFillColor(fill)
    if stroke:
        c.setStrokeColor(stroke)
        c.setLineWidth(sw)
    if r > 0:
        c.roundRect(x, y, w, h, r, fill=1 if fill else 0, stroke=1 if stroke else 0)
    else:
        c.rect(x, y, w, h, fill=1 if fill else 0, stroke=1 if stroke else 0)

def txt(c, x, y, text, font='DJV', size=12, color=C.dark, align='left', max_w=None):
    c.setFont(font, size)
    c.setFillColor(color)
    if align == 'center' and max_w:
        c.drawCentredString(x + max_w/2, y, text)
    elif align == 'right' and max_w:
        c.drawRightString(x + max_w, y, text)
    else:
        c.drawString(x, y, text)

def wrap_txt(c, x, y, text, font='DJV', size=11, color=C.dark, max_w=500, leading=16):
    c.setFont(font, size)
    c.setFillColor(color)
    chars = int(max_w / (size * 0.52))
    lines = []
    for line in text.split('\n'):
        if len(line) <= chars:
            lines.append(line)
        else:
            lines.extend(textwrap.wrap(line, width=chars))
    for i, line in enumerate(lines):
        c.drawString(x, y - i * leading, line)
    return y - len(lines) * leading

def header(c, title, page):
    # Top accent bar
    rect(c, 0, PH - 6*mm, PW, 6*mm, fill=C.primary)
    # Page number
    txt(c, PW - 25*mm, PH - 4.5*mm, str(page), 'DJVB', 9, C.white, 'right')
    # Title
    txt(c, 20*mm, PH - 22*mm, title, 'DJVB', 26, C.primary)
    # Underline
    rect(c, 20*mm, PH - 26*mm, 50*mm, 1.5*mm, fill=C.secondary)
    # Footer
    rect(c, 0, 0, PW, 10*mm, fill=C.dark)
    txt(c, 20*mm, 3.5*mm, 'TemuDok  |  Dokumentasi Aplikasi  |  2025', 'DJV', 8, C.grayLt, 'center', PW - 40*mm)

def card(c, x, y, w, h, fill=C.white, border=C.border, r=8, shadow=False):
    if shadow:
        rect(c, x+1, y-1, w, h, fill=HexColor("#E2E8F0"), r=r)
    rect(c, x, y, w, h, fill=fill, stroke=border, sw=0.5, r=r)

def badge(c, x, y, text, bg, fg=C.white, w=None, h=8*mm, r=4):
    tw = w or (len(text) * 2.5*mm + 6*mm)
    rect(c, x, y, tw, h, fill=bg, r=r)
    txt(c, x, y + 1.8*mm, text, 'DJVB', 9, fg, 'center', tw)

def arrow_right(c, x, y, color=C.gray):
    c.setFillColor(color)
    c.setFont('DJVB', 10)
    c.drawString(x, y, '\u25B6')

# ── SLIDE 1: Cover ────────────────────────────────────────────────
def slide_cover(c):
    # Full background
    rect(c, 0, 0, PW, PH, fill=C.primary)

    # Decorative circles
    c.setFillColor(HexColor("#22D3EE"))
    c.circle(PW * 0.85, PH * 0.7, 140, fill=1, stroke=0)
    c.setFillColor(HexColor("#06B6D4"))
    c.circle(PW * 0.1, PH * 0.15, 80, fill=1, stroke=0)
    c.setFillColor(HexColor("#0E7490"))
    c.circle(PW * 0.95, PH * 0.2, 60, fill=1, stroke=0)

    # Semi-transparent overlay
    rect(c, PW * 0.2, PH * 0.15, PW * 0.6, PH * 0.7, fill=Color(1, 1, 1, alpha=0.12), r=20)

    # Logo
    img(c, "assets/icons/logo_janjitemu.png", PW/2 - 18*mm, PH/2 + 42*mm, 36*mm, 36*mm)

    # Title
    txt(c, 0, PH/2 + 8*mm, 'TemuDok', 'DJVB', 52, C.white, 'center', PW)
    txt(c, 0, PH/2 - 12*mm, 'Temu Dokter', 'DJV', 20, C.white, 'center', PW)
    rect(c, PW/2 - 25*mm, PH/2 - 18*mm, 50*mm, 1*mm, fill=C.white)

    # Subtitle
    txt(c, 0, PH/2 - 32*mm, 'Platform Pendaftaran Janji Temu Dokter Online', 'DJV', 14, C.white, 'center', PW)
    txt(c, 0, PH/2 - 48*mm, 'Flutter  \u2022  Supabase  \u2022  Riverpod  \u2022  GoRouter', 'DJV', 11, C.secLt, 'center', PW)

    # Bottom
    txt(c, 0, 18*mm, 'Dokumentasi Proyek  |  2025', 'DJV', 10, C.secLt, 'center', PW)

    # Hero image
    img(c, "assets/images/doctor_patient.webp", PW/2 - 35*mm, PH/2 - 125*mm, 70*mm, 48*mm)

    c.showPage()

# ── SLIDE 2: Latar Belakang ──────────────────────────────────────
def slide_latar_belakang(c):
    rect(c, 0, 0, PW, PH, fill=C.bg)
    header(c, 'Latar Belakang', 2)

    y = PH - 38*mm

    # Section: Masalah
    txt(c, 20*mm, y, 'Masalah yang Dihadapi', 'DJVB', 16, C.dark)
    y -= 10*mm

    problems = [
        (C.red,    'Antrean Panjang',           'Pasien harus datang lebih awal dan menunggu berjam-jam hanya untuk nomor antrean di klinik.'),
        (C.orange, 'Jadwal Dokter Tidak Jelas', 'Pasien tidak mengetahui kapan dokter spesialis berpraktik, sehingga datang di hari yang salah.'),
        (C.purple, 'Pendaftaran Manual',        'Banyak klinik masih menggunakan kertas, rentan kesalahan data dan kehilangan catatan.'),
        (C.yellow, 'Pembayaran Tunai',          'Belum ada opsi pembayaran digital yang terintegrasi dengan sistem klinik.'),
        (C.pink,   'Riwayat Sulit Diakses',     'Pasien kesulitan melihat riwayat kunjungan, dokter, keluhan, dan biaya sebelumnya.'),
        (C.primary,'Manajemen Tidak Efisien',   'Pihak klinik kesulitan mengelola jadwal dokter dan data pasien secara digital.'),
    ]

    for i, (color, title, desc) in enumerate(problems):
        col = i % 2
        row = i // 2
        bx = 20*mm + col * 170*mm
        by = y - row * 42*mm

        card(c, bx, by - 28*mm, 160*mm, 35*mm, shadow=True)

        # Color accent bar
        rect(c, bx, by + 2*mm, 4*mm, 28*mm, fill=color, r=2)

        # Number circle
        c.setFillColor(color)
        c.circle(bx + 16*mm, by + 12*mm, 6*mm, fill=1, stroke=0)
        txt(c, bx + 13*mm, by + 9*mm, str(i+1), 'DJVB', 10, C.white)

        txt(c, bx + 26*mm, by + 8*mm, title, 'DJVB', 11, C.dark)
        wrap_txt(c, bx + 26*mm, by - 2*mm, desc, 'DJV', 9, C.gray, max_w=125*mm, leading=12)

    # Right side image
    img(c, "assets/images/doctor_patient.webp", PW - 52*mm, PH/2 - 60*mm, 42*mm, 70*mm)

    c.showPage()

# ── SLIDE 3: Solusi ──────────────────────────────────────────────
def slide_solusi(c):
    rect(c, 0, 0, PW, PH, fill=C.bg)
    header(c, 'Solusi TemuDok', 3)

    y = PH - 38*mm

    solutions = [
        (C.green,   'Pendaftaran Online',     'Pilih poli, dokter, jadwal dari rumah tanpa perlu datang ke klinik untuk antre.'),
        (C.primary, 'Jadwal Real-Time',       'Jadwal praktik dokter dan slot waktu tersedia ditampilkan secara langsung.'),
        (C.purple,  'Data Digital',           'Semua data tersimpan di PostgreSQL (Supabase), tidak ada kehilangan data.'),
        (C.yellow,  'Pembayaran Digital',     'Bayar booking fee dan pelunasan biaya pemeriksaan melalui aplikasi.'),
        (C.pink,    'Riwayat Transparan',     'Riwayat kunjungan lengkap dengan filter tanggal, status, dan detail pembayaran.'),
        (C.red,     'Admin Dashboard',        'Kelola data dokter — tambah, edit, nonaktifkan — dari aplikasi tanpa akses DB langsung.'),
    ]

    for i, (color, title, desc) in enumerate(solutions):
        col = i % 2
        row = i // 2
        bx = 20*mm + col * 195*mm
        by = y - row * 50*mm

        card(c, bx, by - 30*mm, 185*mm, 40*mm, shadow=True)

        # Top color bar
        rect(c, bx, by + 5*mm, 185*mm, 8*mm, fill=color, r=4)
        txt(c, bx + 6*mm, by + 6.5*mm, title, 'DJVB', 12, C.white)

        # Checkmark
        c.setFillColor(C.green)
        c.setFont('DJVB', 14)
        c.drawString(bx + 6*mm, by - 8*mm, '\u2713')

        txt(c, bx + 16*mm, by - 8*mm, desc, 'DJV', 10, C.gray)

    # Bottom: Tujuan
    y2 = y - 165*mm
    card(c, 20*mm, y2 - 30*mm, PW - 40*mm, 38*mm, fill=C.primaryLt, border=C.primary, r=10)
    txt(c, 28*mm, y2 + 2*mm, 'Tujuan Aplikasi', 'DJVB', 13, C.primary)

    tujuan = [
        'Permudah pendaftaran janji temu dokter online',
        'Kurangi waktu tunggu dan antrean di fasilitas kesehatan',
        'Sediakan akses riwayat pemeriksaan yang mudah',
        'Kemudahan manajemen data dokter bagi klinik/admin',
        'Wujudkan sistem kesehatan digital yang terintegrasi',
    ]

    for i, t in enumerate(tujuan):
        col = i % 3
        row = i // 3
        tx = 30*mm + col * 115*mm
        ty = y2 - 10*mm - row * 10*mm
        c.setFillColor(C.primary)
        c.setFont('DJVB', 9)
        c.drawString(tx, ty, '\u2022')
        txt(c, tx + 5*mm, ty, t, 'DJV', 9, C.dark)

    c.showPage()

# ── SLIDE 4: Role ────────────────────────────────────────────────
def slide_role(c):
    rect(c, 0, 0, PW, PH, fill=C.bg)
    header(c, 'Role Pengguna', 4)

    y = PH - 40*mm

    # Patient card
    card(c, 20*mm, y - 75*mm, 190*mm, 85*mm, shadow=True)
    rect(c, 20*mm, y + 5*mm, 190*mm, 10*mm, fill=C.primary, r=6)
    txt(c, 26*mm, y + 7*mm, 'Patient (Pengguna Biasa)', 'DJVB', 14, C.white)

    patient_features = [
        'Booking janji temu dokter online',
        'Lihat pemeriksaan mendatang',
        'Riwayat kunjungan dengan filter',
        'Bayar booking fee & pelunasan',
        'Kelola profil',
    ]

    ty = y - 8*mm
    for f in patient_features:
        c.setFillColor(C.primary)
        c.setFont('DJVB', 10)
        c.drawString(28*mm, ty, '\u2713')
        txt(c, 36*mm, ty, f, 'DJV', 10, C.dark)
        ty -= 8*mm

    # Image
    img(c, "assets/images/poli_umum.jpg", 20*mm, y - 130*mm, 90*mm, 50*mm)
    img(c, "assets/images/poli_anak.jpg", 115*mm, y - 130*mm, 90*mm, 50*mm)

    # Admin card
    card(c, 232*mm, y - 75*mm, 190*mm, 85*mm, shadow=True)
    rect(c, 232*mm, y + 5*mm, 190*mm, 10*mm, fill=C.yellow, r=6)
    txt(c, 238*mm, y + 7*mm, 'Admin (Kelola Dokter)', 'DJVB', 14, C.white)

    admin_features = [
        'Dashboard daftar dokter (aktif+nonaktif)',
        'Tambah dokter baru',
        'Edit data dokter',
        'Nonaktifkan / Aktifkan dokter',
        'Bottom nav: Beranda + Profil saja',
    ]

    ty = y - 8*mm
    for f in admin_features:
        c.setFillColor(C.yellow)
        c.setFont('DJVB', 10)
        c.drawString(240*mm, ty, '\u2713')
        txt(c, 248*mm, ty, f, 'DJV', 10, C.dark)
        ty -= 8*mm

    # Images
    img(c, "assets/images/dokter_ahli.webp", 232*mm, y - 130*mm, 90*mm, 50*mm)
    img(c, "assets/images/jadwal_fleksibel.jpg", 327*mm, y - 130*mm, 90*mm, 50*mm)

    c.showPage()

# ── SLIDE 5: Flow ────────────────────────────────────────────────
def slide_flow(c):
    rect(c, 0, 0, PW, PH, fill=C.bg)
    header(c, 'Flow Aplikasi', 5)

    y = PH - 40*mm

    # Patient flow
    txt(c, 20*mm, y, 'Patient Flow', 'DJVB', 15, C.primary)
    y -= 12*mm

    steps_p = ['Login', 'Beranda', 'Pilih Poli', 'Pilih Dokter', 'Pilih Jadwal', 'Isi Data', 'Konfirmasi', 'Bayar', 'Selesai']
    sx = 20*mm
    for i, s in enumerate(steps_p):
        sw = 32*mm
        rect(c, sx, y - 8*mm, sw, 10*mm, fill=C.primary, r=5)
        txt(c, sx, y - 5.5*mm, s, 'DJVB', 8, C.white, 'center', sw)
        if i < len(steps_p) - 1:
            arrow_right(c, sx + sw + 1*mm, y - 5*mm, C.grayLt)
        sx += sw + 6*mm

    y -= 28*mm

    # Admin flow
    txt(c, 20*mm, y, 'Admin Flow', 'DJVB', 15, C.yellow)
    y -= 12*mm

    steps_a = ['Login', 'Dashboard Dokter', 'Tambah/Edit', 'Nonaktifkan']
    sx = 20*mm
    for i, s in enumerate(steps_a):
        sw = 42*mm
        rect(c, sx, y - 8*mm, sw, 10*mm, fill=C.yellow, r=5)
        txt(c, sx, y - 5.5*mm, s, 'DJVB', 9, C.white, 'center', sw)
        if i < len(steps_a) - 1:
            arrow_right(c, sx + sw + 1*mm, y - 5*mm, C.grayLt)
        sx += sw + 6*mm

    y -= 35*mm

    # Status flow
    txt(c, 20*mm, y, 'Booking Status Flow', 'DJVB', 15, C.dark)
    y -= 12*mm

    statuses = [
        (C.yellow,  'waiting'),
        (C.green,   'confirmed'),
        (C.primary, 'ongoing'),
        (C.green,   'completed'),
    ]

    sx = 20*mm
    for i, (col, s) in enumerate(statuses):
        sw = 40*mm
        rect(c, sx, y - 8*mm, sw, 10*mm, fill=col, r=5)
        txt(c, sx, y - 5.5*mm, s, 'DJVB', 9, C.white, 'center', sw)
        if i < len(statuses) - 1:
            arrow_right(c, sx + sw + 1*mm, y - 5*mm, C.grayLt)
        sx += sw + 6*mm

    # Cancel branch
    rect(c, sx + 5*mm, y - 8*mm, 30*mm, 10*mm, fill=C.red, r=5)
    txt(c, sx + 5*mm, y - 5.5*mm, 'cancelled', 'DJVB', 8, C.white, 'center', 30*mm)
    c.setFillColor(C.grayLt)
    c.setFont('DJV', 8)
    c.drawString(20*mm, y - 25*mm, 'waiting也可以 → cancelled')

    y -= 50*mm

    # Bottom images grid
    imgs = [
        "assets/images/poli_umum.jpg",
        "assets/images/poli_gigi.jpg",
        "assets/images/poli_anak.jpg",
        "assets/images/poli_penyakit_dalam.webp",
        "assets/images/poli_mata.jpg",
    ]

    iw = 55*mm
    ix = 20*mm
    for im in imgs:
        img(c, im, ix, y, iw, 40*mm)
        ix += iw + 8*mm

    c.showPage()

# ── SLIDE 6: Tech Stack ─────────────────────────────────────────
def slide_tech(c):
    rect(c, 0, 0, PW, PH, fill=C.bg)
    header(c, 'Tech Stack', 6)

    y = PH - 40*mm

    techs = [
        (C.primary, 'Flutter',      'Framework',       'Mobile App (Dart)'),
        (C.green,   'Riverpod',     'State Mgmt',      'Provider / Notifier'),
        (C.purple,  'GoRouter',     'Routing',          'Nav + Shell Route'),
        (C.yellow,  'Supabase',     'Backend + DB',     'PostgreSQL + Auth'),
        (C.pink,    'Hive',         'Local Storage',    'Auth Session Cache'),
        (C.red,     'Firebase',     'Push Notify',      'FCM (tersedia)'),
        (C.orange,  'Dio/Retrofit', 'Networking',       'HTTP Client'),
        (C.primary, 'Image Picker', 'File Upload',      'Foto dari galeri'),
    ]

    for i, (color, name, cat, detail) in enumerate(techs):
        col = i % 4
        row = i // 4
        bx = 20*mm + col * 105*mm
        by = y - row * 45*mm

        card(c, bx, by - 28*mm, 95*mm, 38*mm, shadow=True)
        rect(c, bx, by + 5*mm, 95*mm, 8*mm, fill=color, r=4)
        txt(c, bx + 5*mm, by + 6.5*mm, name, 'DJVB', 12, C.white)
        txt(c, bx + 5*mm, by - 5*mm, cat, 'DJVB', 10, C.dark)
        txt(c, bx + 5*mm, by - 15*mm, detail, 'DJV', 9, C.gray)

    # Supabase config box
    y2 = y - 115*mm
    card(c, 20*mm, y2 - 25*mm, PW - 40*mm, 35*mm, fill=C.primaryLt, border=C.primary, r=10)
    txt(c, 28*mm, y2 + 3*mm, 'Supabase Configuration', 'DJVB', 14, C.primary)
    txt(c, 28*mm, y2 - 8*mm, 'URL: https://mqqsetcsfwjrqszuuksv.supabase.co   |   Region: Northeast Asia (Tokyo)', 'DJV', 10, C.dark)
    txt(c, 28*mm, y2 - 18*mm, 'Auth: Email + Password (confirmation disabled)   |   RLS: Active on profiles & bookings', 'DJV', 10, C.dark)

    c.showPage()

# ── SLIDE 7: Database Schema ────────────────────────────────────
def slide_database(c):
    rect(c, 0, 0, PW, PH, fill=C.bg)
    header(c, 'Database Schema', 7)

    y = PH - 38*mm

    tables = [
        ('profiles',  C.primary, ['id (UUID PK)', 'name', 'phone', 'email', 'role', 'photo_url']),
        ('poli',      C.green,   ['id (Serial PK)', 'name', 'description', 'icon_name', 'image_asset', 'active']),
        ('doctors',   C.yellow,  ['id (Serial PK)', 'poli_id (FK)', 'name', 'specialization', 'photo_asset', 'rating', 'price', 'active']),
        ('bookings',  C.pink,    ['id (UUID PK)', 'user_id (FK)', 'booking_code', 'doctor_id', 'poli_name', 'date', 'time', 'status', 'price']),
    ]

    tw = (PW - 55*mm) / 4
    for i, (name, color, cols) in enumerate(tables):
        bx = 20*mm + i * (tw + 4*mm)

        # Header
        rect(c, bx, y - 8*mm, tw, 10*mm, fill=color, r=5)
        txt(c, bx, y - 5.5*mm, name, 'DJVB', 11, C.white, 'center', tw)

        # Columns
        ty = y - 18*mm
        for col in cols:
            rect(c, bx + 2*mm, ty - 4*mm, tw - 4*mm, 7*mm, fill=C.white, stroke=C.border, r=3)
            txt(c, bx + 5*mm, ty - 2*mm, col, 'DJV', 8, C.dark)
            ty -= 10*mm

    # RLS section
    y2 = y - 105*mm
    txt(c, 20*mm, y2, 'Row-Level Security (RLS)', 'DJVB', 14, C.dark)
    y2 -= 10*mm

    rls = [
        ('bookings', C.pink,   'SELECT / INSERT / UPDATE  WHERE auth.uid() = user_id'),
        ('profiles', C.primary,'SELECT / UPDATE / INSERT  WHERE auth.uid() = id'),
        ('doctors',  C.yellow, 'No RLS (public read)'),
        ('poli',     C.green,  'No RLS (public read)'),
    ]

    for tbl, color, policy in rls:
        badge(c, 20*mm, y2 - 2*mm, tbl, color, w=28*mm)
        txt(c, 52*mm, y2 - 1*mm, policy, 'DJV', 10, C.dark)
        y2 -= 12*mm

    # Trigger
    y2 -= 5*mm
    card(c, 20*mm, y2 - 18*mm, PW - 40*mm, 22*mm, fill=C.primaryLt, border=C.primary, r=6)
    txt(c, 28*mm, y2 - 3*mm, 'Trigger: on_auth_user_created', 'DJVB', 11, C.primary)
    txt(c, 28*mm, y2 - 12*mm, 'Auto-create profile saat user register  \u2192  INSERT INTO profiles (id, name, phone, email)', 'DJV', 9, C.dark)

    c.showPage()

# ── SLIDE 8: Routes ─────────────────────────────────────────────
def slide_routes(c):
    rect(c, 0, 0, PW, PH, fill=C.bg)
    header(c, 'Route Map', 8)

    y = PH - 38*mm

    # Auth routes
    txt(c, 20*mm, y, 'Auth Routes', 'DJVB', 14, C.red)
    y -= 10*mm

    auth_r = ['/splash', '/login', '/register', '/verifikasi', '/lupa-password', '/reset-password']
    sx = 20*mm
    for r in auth_r:
        rw = max(30*mm, len(r) * 2.6*mm + 6*mm)
        rect(c, sx, y - 6*mm, rw, 9*mm, fill=C.red, r=4)
        txt(c, sx, y - 3.5*mm, r, 'DJV', 8, C.white, 'center', rw)
        sx += rw + 3*mm

    y -= 22*mm

    # Patient routes
    txt(c, 20*mm, y, 'Patient Routes (Bottom Nav: Beranda, Booking, Riwayat, Profil)', 'DJVB', 14, C.primary)
    y -= 10*mm

    patient_r = [
        ('/home', 'Beranda'), ('/booking', 'Pilih Poli'), ('/booking/dokter', 'Pilih Dokter'),
        ('/booking/jadwal', 'Jadwal'), ('/booking/data', 'Isi Data'), ('/booking/konfirmasi', 'Konfirmasi'),
        ('/booking/pembayaran', 'Bayar'), ('/booking/sukses', 'Sukses'),
        ('/history', 'Riwayat'), ('/history/detail', 'Detail'), ('/history/pembayaran', 'Full Pay'),
        ('/profile', 'Profil'), ('/profile/edit', 'Edit'),
    ]

    sx = 20*mm
    for path, label in patient_r:
        rw = max(28*mm, len(path) * 2.4*mm + 4*mm)
        if sx + rw > PW - 25*mm:
            sx = 20*mm
            y -= 16*mm
        rect(c, sx, y - 6*mm, rw, 12*mm, fill=C.primary, r=4)
        txt(c, sx, y - 1*mm, path, 'DJV', 7, C.white, 'center', rw)
        txt(c, sx, y - 8.5*mm, label, 'DJV', 6, C.secLt, 'center', rw)
        sx += rw + 2*mm

    y -= 30*mm

    # Admin routes
    txt(c, 20*mm, y, 'Admin Routes (Bottom Nav: Beranda, Profil)', 'DJVB', 14, C.yellow)
    y -= 10*mm

    admin_r = [('/home', 'Dashboard'), ('/admin/doctor/add', 'Tambah Dokter'), ('/admin/doctor/edit', 'Edit Dokter'), ('/profile', 'Profil')]
    sx = 20*mm
    for path, label in admin_r:
        rw = max(35*mm, len(path) * 2.8*mm + 4*mm)
        rect(c, sx, y - 6*mm, rw, 12*mm, fill=C.yellow, r=4)
        txt(c, sx, y - 1*mm, path, 'DJV', 8, C.white, 'center', rw)
        txt(c, sx, y - 8.5*mm, label, 'DJV', 7, C.white, 'center', rw)
        sx += rw + 3*mm

    c.showPage()

# ── SLIDE 9: Fitur ──────────────────────────────────────────────
def slide_fitur(c):
    rect(c, 0, 0, PW, PH, fill=C.bg)
    header(c, 'Fitur Utama', 9)

    y = PH - 38*mm

    features = [
        (C.red,     'Auth Lengkap',      'Register, Login, Logout, Lupa Password via Supabase Auth', 'assets/images/poli_umum.jpg'),
        (C.primary, 'Booking Online',     'Pilih Poli \u2192 Dokter \u2192 Jadwal \u2192 Bayar secara digital', 'assets/images/doctor_patient.webp'),
        (C.green,   'Riwayat Booking',    'Filter 7 hari / 1 bulan / semua, urutkan terdekat', 'assets/images/poli_gigi.jpg'),
        (C.yellow,  'Admin Dashboard',    'Kelola dokter: tambah, edit, nonaktifkan/aktifkan', 'assets/images/dokter_ahli.webp'),
        (C.purple,  'Soft Delete',        'Dokter tidak dihapus, hanya active = false', 'assets/images/jadwal_fleksibel.jpg'),
        (C.pink,    'Image Picker',       'Upload foto dokter dari galeri HP', 'assets/images/fasilitas_modern.jpg'),
    ]

    for i, (color, title, desc, img_path) in enumerate(features):
        col = i % 2
        row = i // 2
        bx = 20*mm + col * (PW - 45*mm) / 2
        by = y - row * 52*mm
        cw = (PW - 50*mm) / 2

        card(c, bx, by - 28*mm, cw, 40*mm, shadow=True)

        # Color accent
        rect(c, bx, by + 5*mm, cw, 8*mm, fill=color, r=4)
        txt(c, bx + 6*mm, by + 6.5*mm, title, 'DJVB', 12, C.white)

        txt(c, bx + 6*mm, by - 6*mm, desc, 'DJV', 10, C.gray)

        # Image
        img(c, img_path, bx + cw - 32*mm, by - 25*mm, 26*mm, 18*mm)

    c.showPage()

# ── SLIDE 10: Data Flow ─────────────────────────────────────────
def slide_data_flow(c):
    rect(c, 0, 0, PW, PH, fill=C.bg)
    header(c, 'Data Flow Summary', 10)

    y = PH - 42*mm

    # Main boxes
    boxes = [
        (C.primary, 'Flutter UI', 'Screens'),
        (C.green,   'Riverpod', 'Providers'),
        (C.yellow,  'Supabase', 'PostgreSQL'),
    ]

    bw = 90*mm
    bx_start = (PW - 3 * bw - 2 * 25*mm) / 2

    for i, (color, name, sub) in enumerate(boxes):
        bx = bx_start + i * (bw + 25*mm)
        rect(c, bx, y - 20*mm, bw, 28*mm, fill=color, r=8)
        txt(c, bx, y - 3*mm, name, 'DJVB', 16, C.white, 'center', bw)
        txt(c, bx, y - 14*mm, sub, 'DJV', 11, Color(1, 1, 1, alpha=0.8), 'center', bw)

        if i < len(boxes) - 1:
            ax = bx + bw + 6*mm
            c.setFillColor(C.gray)
            c.setFont('DJVB', 14)
            c.drawString(ax, y - 10*mm, '\u25B6\u25B6')

    # Hive box
    hy = y - 55*mm
    hx = bx_start + bw + 25*mm
    rect(c, hx, hy - 12*mm, bw, 18*mm, fill=C.pink, r=8)
    txt(c, hx, hy - 2*mm, 'Hive (Local Cache)', 'DJVB', 11, C.white, 'center', bw)
    txt(c, hx, hy - 11*mm, 'Auth Session Only', 'DJV', 8, Color(1, 1, 1, alpha=0.8), 'center', bw)

    # Arrow down
    c.setFillColor(C.gray)
    c.setFont('DJVB', 12)
    c.drawString(hx + bw/2 - 2*mm, y - 23*mm, '\u25BC')

    y2 = y - 80*mm

    # Detail flows
    txt(c, 20*mm, y2, 'Data Flow Details', 'DJVB', 14, C.dark)
    y2 -= 12*mm

    flows = [
        (C.red,     'Auth',      'Supabase Auth \u2192 profile di Supabase \u2192 cache session di Hive'),
        (C.green,   'Doctors',   'Supabase doctors table \u2192 Riverpod FutureProvider \u2192 UI'),
        (C.primary, 'Bookings',  'Supabase bookings table \u2192 Riverpod StateNotifierProvider \u2192 UI'),
        (C.yellow,  'Poli',      'mockPoliList (lokal) \u2192 UI  (belum aktif dari Supabase)'),
        (C.pink,    'Schedule',  'generateMockSlots() (lokal) \u2192 UI'),
    ]

    for color, label, desc in flows:
        badge(c, 20*mm, y2 - 2*mm, label, color, w=25*mm)
        txt(c, 50*mm, y2 - 1*mm, desc, 'DJV', 10, C.dark)
        y2 -= 12*mm

    # Bottom images
    y3 = y2 - 20*mm
    img(c, "assets/images/dokter_ahli.webp", 20*mm, y3, 60*mm, 40*mm)
    img(c, "assets/images/jadwal_fleksibel.jpg", 90*mm, y3, 60*mm, 40*mm)
    img(c, "assets/images/poli_penyakit_dalam.webp", 160*mm, y3, 60*mm, 40*mm)
    img(c, "assets/images/poli_mata.jpg", 230*mm, y3, 60*mm, 40*mm)
    img(c, "assets/images/poli_gigi.jpg", 300*mm, y3, 60*mm, 40*mm)

    c.showPage()

# ── SLIDE 11: Closing ───────────────────────────────────────────
def slide_closing(c):
    rect(c, 0, 0, PW, PH, fill=C.primary)

    # Decorative
    c.setFillColor(HexColor("#22D3EE"))
    c.circle(PW * 0.15, PH * 0.8, 100, fill=1, stroke=0)
    c.setFillColor(HexColor("#0E7490"))
    c.circle(PW * 0.9, PH * 0.25, 70, fill=1, stroke=0)

    # Semi-transparent overlay
    rect(c, PW * 0.2, PH * 0.2, PW * 0.6, PH * 0.6, fill=Color(1, 1, 1, alpha=0.1), r=16)

    # Logo
    img(c, "assets/icons/logo_janjitemu.png", PW/2 - 18*mm, PH/2 + 40*mm, 36*mm, 36*mm)

    # Text
    txt(c, 0, PH/2 + 2*mm, 'Terima Kasih', 'DJVB', 44, C.white, 'center', PW)
    rect(c, PW/2 - 30*mm, PH/2 - 6*mm, 60*mm, 1*mm, fill=C.white)
    txt(c, 0, PH/2 - 18*mm, 'TemuDok  \u2014  Temu Dokter Online', 'DJV', 16, C.white, 'center', PW)
    txt(c, 0, PH/2 - 35*mm, 'Flutter  +  Supabase  +  Riverpod  +  GoRouter', 'DJV', 12, C.secLt, 'center', PW)

    c.showPage()

# ── MAIN ──────────────────────────────────────────────────────────
def main():
    out = os.path.join(BASE, "DOKUMENTASI.pdf")
    c = canvas.Canvas(out, pagesize=landscape(A4))
    c.setTitle("TemuDok - Dokumentasi Aplikasi")
    c.setAuthor("TemuDok Team")

    slide_cover(c)
    slide_latar_belakang(c)
    slide_solusi(c)
    slide_role(c)
    slide_flow(c)
    slide_tech(c)
    slide_database(c)
    slide_routes(c)
    slide_fitur(c)
    slide_data_flow(c)
    slide_closing(c)

    c.save()
    print(f"✅ PDF generated: {out}")
    print(f"   Size: {os.path.getsize(out) / 1024 / 1024:.1f} MB")

if __name__ == "__main__":
    main()
