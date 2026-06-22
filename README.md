# 📱 SIKAP - Sistem Informasi Aman Pembiayaan

<p align="center">
  <img src="assets/logo.png" alt="SIKAP Logo" width="120" style="border-radius: 24px; box-shadow: 0px 8px 16px rgba(0, 0, 0, 0.15);" />
</p>

<p align="center">
  <b>Aplikasi Pemantau Risiko & Manajemen Cicilan Kredit Cerdas Berbasis Flutter dan Supabase</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.8+-54C5F8?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.8+-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Supabase-Backend-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white" alt="Supabase" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-1A233A?style=for-the-badge" alt="Platforms" />
</p>

---

## 📖 Tentang SIKAP

**SIKAP** (Sistem Informasi Aman Pembiayaan) adalah aplikasi mobile yang dirancang untuk membantu pengguna mengontrol pengeluaran kredit atau cicilan bulanan secara bijak. Melalui kalkulasi rasio cicilan terhadap pendapatan bulanan bersih, SIKAP mendeteksi tingkat risiko finansial secara real-time dan memberikan peringatan dini serta edukasi finansial agar pengguna terhindar dari bahaya gagal bayar (*default*).

Aplikasi ini menggunakan **Supabase** sebagai *backend* untuk menangani autentikasi pengguna, penyimpanan data transaksi secara aman, penyimpanan berkas avatar, serta notifikasi/pengingat berbasis database.

---

## 🌟 Fitur Utama

### 1. 📊 Analisis Risiko Finansial Real-Time
Aplikasi secara dinamis menghitung persentase beban cicilan terhadap pendapatan tetap bulanan bersih (*debt-to-income ratio*) dan membaginya ke dalam 3 level risiko:
*   🟢 **Aman**: Beban cicilan $\le$ 30% dari total pendapatan bulanan.
*   🟡 **Waspada**: Beban cicilan berkisar antara 31% - 50% dari total pendapatan bulanan.
*   🔴 **Bahaya**: Beban cicilan melebihi 50% dari total pendapatan bulanan.

### 2. ➕ Pencatatan Pembiayaan (Kredit) Baru
Pengguna dapat menambahkan data cicilan baru dengan menentukan:
*   Kategori barang (Kendaraan, Gadget, Hunian, Usaha)
*   Harga pokok barang
*   Tenor kredit (dalam bulan)
*   Bunga bulanan (%)
*   Tanggal dimulainya kredit

### 📅 3. Pembuatan Jadwal Tagihan Bulanan Otomatis
Ketika pembiayaan disimpan, sistem akan secara otomatis membuat jadwal cicilan bulanan lengkap dengan tanggal jatuh tempo dari bulan ke-1 hingga akhir tenor (*bulk insertion* ke database Supabase).

### 🔔 4. Pengingat Jatuh Tempo Otomatis (H-3)
Setiap kali membuka dashboard, sistem memindai tagihan yang belum lunas. Jika ada tagihan yang jatuh tempo dalam rentang 0 hingga 3 hari kedepan, aplikasi akan secara otomatis mengirimkan notifikasi pengingat (*reminder*) ke panel notifikasi pengguna.

### 🎥 5. Kelas Literasi Finansial
Integrasi pemutaran video edukasi eksternal (YouTube) mengenai cara mengatur gaji, berinvestasi sejak dini, serta tips menghindari jebakan pinjaman online (pinjol) ilegal.

### 👤 6. Manajemen Profil & Avatar
Sistem pendaftaran dan masuk akun yang terintegrasi langsung dengan Supabase Auth, lengkap dengan fitur edit nama serta unggah foto profil (avatar) ke Supabase Storage.

---

## 🛠️ Tech Stack & Dependencies

*   **Frontend**: Flutter (Dart) - Material 3 Design
*   **Backend & Database**: Supabase (PostgreSQL, Realtime, Auth, Storage)
*   **Dependencies Utama**:
    *   `supabase_flutter`: Integrasi SDK Supabase ke Flutter.
    *   `url_launcher`: Menghubungkan tautan video edukasi ke aplikasi YouTube eksternal.
    *   `intl`: Memformat angka mata uang Rupiah dan tanggal waktu.
    *   `image_picker`: Memilih foto profil dari galeri ponsel.
    *   `flutter_launcher_icons`: Konfigurasi generator ikon aplikasi.

---

## 🗄️ Desain Database (Supabase)

Berikut adalah struktur tabel yang digunakan pada database Supabase untuk mendukung aplikasi SIKAP. Skema SQL lengkap dapat Anda temukan pada file [supabase.sql](./supabase.sql).

```mermaid
erDiagram
    users ||--|| profiles : "has"
    users ||--o{ cicilan : "creates"
    users ||--o{ pembayaran_cicilan : "pays"
    users ||--o{ notifications : "receives"
    cicilan ||--o{ pembayaran_cicilan : "generates"

    profiles {
        uuid id PK
        text full_name
        text avatar_url
        timestamp updated_at
    }

    cicilan {
        uuid id PK
        uuid user_id FK
        text nama_barang
        text kategori
        numeric harga_pokok
        integer tenor_bulan
        numeric bunga_harian_persen
        numeric gaji_tetap
        timestamp tanggal_mulai
        timestamp tanggal_selesai
        text status
        timestamp created_at
    }

    pembayaran_cicilan {
        uuid id PK
        uuid cicilan_id FK
        uuid user_id FK
        integer bulan_ke
        numeric nominal_bayar
        timestamp jatuh_tempo
        text status
        timestamp tanggal_bayar_asli
        timestamp created_at
    }

    notifications {
        uuid id PK
        uuid user_id FK
        text title
        text message
        text category
        text type
        boolean is_read
        timestamp created_at
    }
```

---

## ⚙️ Cara Memulai & Instalasi

### 1. Prasyarat
Pastikan Anda sudah menginstal alat-alat berikut pada perangkat Anda:
*   [Flutter SDK](https://docs.flutter.dev/get-started/install) (versi terbaru direkomendasikan)
*   [Dart SDK](https://dart.dev/get-started)
*   Akun dan Project [Supabase](https://supabase.com/) yang aktif

### 2. Setup Database Supabase
1. Masuk ke dashboard Supabase Anda.
2. Buka menu **SQL Editor**.
3. Salin dan jalankan seluruh query SQL dari file [supabase.sql](./supabase.sql) untuk membuat tabel, fungsi pemicu (*trigger*), dan kebijakan akses keamanan RLS.
4. Buat bucket penyimpanan bernama `avatars` di menu **Storage** Supabase dan ubah hak aksesnya menjadi publik agar foto profil dapat diakses.

### 3. Kloning Repositori
```bash
git clone https://github.com/USERNAME/sikap.git
cd sikap
```

### 4. Konfigurasi Kredensial Supabase
Buka file `lib/main.dart` dan perbarui URL serta Anon Key Supabase sesuai dengan project Anda pada baris berikut:
```dart
await Supabase.initialize(
  url: 'https://PROJECT_URL_KAMU.supabase.co',
  anonKey: 'ANON_KEY_KAMU',
);
```

### 5. Unduh Dependency & Jalankan Aplikasi
Jalankan perintah berikut di terminal Anda:
```bash
# Mengunduh packages yang dibutuhkan
flutter pub get

# Menjalankan aplikasi ke emulator/perangkat fisik
flutter run
```

---

## 📂 Struktur Project

```text
lib/
├── main.dart             # Inisialisasi Supabase, tema global, & routing root.
├── landingpage.dart      # Halaman awal sambutan aplikasi (masuk / daftar).
├── login.dart            # Formulir masuk akun via Supabase Auth.
├── daftar.dart           # Pendaftaran akun baru & sinkronisasi otomatis ke profil.
├── home.dart             # Dashboard utama (rasio risiko, sisa pendapatan, pintasan).
├── tambah_cicilan.dart   # Halaman pembuatan kredit baru & kalkulasi estimasi cicilan.
├── riwayat_cicilan.dart  # Histori pembayaran bulanan & tombol pelunasan per bulan.
├── kelas_literasi.dart   # Filter video edukasi keuangan (YouTube Integration).
├── notification_page.dart# Panel notifikasi pengingat & riwayat pembayaran.
└── profile_page.dart     # Pengaturan informasi akun & unggah avatar.
```

---

## 📸 Tampilan Antarmuka (Aset)

Aset visual pendukung UI yang digunakan dalam aplikasi ini meliputi:
*   **Logo Utama**: `assets/logo.png`
*   **Halaman Awal**: `assets/Ewallet.png`
*   **Visual Login**: `assets/Login.png`

---

## ⚖️ Lisensi
Aplikasi ini dikembangkan untuk kebutuhan pemantauan keuangan pribadi. Anda bebas memodifikasi dan membagikan ulang proyek ini untuk keperluan pembelajaran.
