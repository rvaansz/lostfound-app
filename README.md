# LostFound

Aplikasi mobile untuk melaporkan, mencari, dan menemukan kembali barang yang hilang, khususnya di lingkungan kampus.

Contoh penggunaan: seorang mahasiswa kehilangan dompet di perpustakaan, lalu membuat laporan kehilangan lewat aplikasi. Mahasiswa lain yang menemukan dompet itu membuat laporan penemuan. Pemilik mengajukan klaim dengan bukti kepemilikan, penemu memeriksanya, dan setelah disetujui keduanya bisa mengatur serah terima barang.

Proyek ini dibuat sebagai Tugas Project Besar UAS mata kuliah Pemrograman Aplikasi Bergerak, dengan syarat Flutter, API, dan database yang terintegrasi dan bukan layanan database siap pakai (*database as a service*).

## Fitur

| Fitur | Keterangan |
|---|---|
| Dashboard | Daftar laporan barang hilang dan barang ditemukan, dengan muat otomatis saat menggulir |
| Laporan kehilangan | Mengunggah nama, kategori, lokasi, tanggal dan jam, deskripsi, serta foto barang yang hilang |
| Laporan penemuan | Sama seperti laporan kehilangan, dengan foto yang wajib dilampirkan |
| Pencarian dan filter | Cari berdasarkan nama dan deskripsi, filter berdasarkan kategori, lokasi, rentang tanggal, dan status |
| Detail barang | Foto, deskripsi, kategori, lokasi, waktu kejadian, dan pelapor |
| Klaim barang | Mengajukan klaim kepemilikan dengan bukti berupa penjelasan dan foto |
| Verifikasi klaim | Penemu (atau admin) menyetujui atau menolak klaim. Nomor HP pihak lawan tampil setelah klaim disetujui |
| Status laporan | Terbuka, dalam verifikasi, dan selesai |
| Riwayat | Laporan dan klaim yang pernah dibuat, lengkap dengan statusnya |

## Teknologi

| Lapisan | Teknologi |
|---|---|
| Aplikasi mobile | Flutter, Provider (state management), `http`, `flutter_secure_storage`, `image_picker`, `intl` |
| Backend | Laravel (REST API) dengan Laravel Sanctum untuk autentikasi token |
| Database | MySQL, dijalankan sendiri (bukan layanan terkelola) |

## Arsitektur

```mermaid
flowchart LR
    app["Aplikasi Flutter<br/>(Provider)"] -->|"HTTP + JSON<br/>Bearer token"| api["REST API<br/>Laravel + Sanctum"]
    api -->|Eloquent| db[("MySQL")]
    api -->|foto| files["Penyimpanan file<br/>storage/app/public"]
```

Aplikasi tidak pernah mengakses database secara langsung. Semua data lewat REST API, dan setiap endpoint (kecuali daftar dan masuk) memerlukan token.

## Struktur repository

```
lostfound/
├── backend/            # REST API (Laravel)
│   ├── app/Http/Controllers/Api/
│   ├── app/Http/Resources/
│   ├── app/Models/
│   ├── database/migrations/
│   └── routes/api.php
├── mobile/             # Aplikasi Flutter
│   └── lib/
│       ├── core/       # klien API, penyimpanan token, format
│       ├── models/
│       ├── services/   # pemanggilan API
│       ├── providers/  # state management
│       ├── screens/
│       └── widgets/
├── docs/
│   ├── erd.md          # rancangan database
│   └── api.md          # dokumentasi API
└── README.md
```

## Prasyarat

- Git
- PHP dan Composer, dengan versi PHP sesuai kebutuhan Laravel pada `backend/composer.json` (Laravel 13 membutuhkan PHP 8.3 atau lebih baru)
- MySQL (misalnya lewat XAMPP)
- Flutter SDK (Dart 3) dan emulator Android atau perangkat Android

## Menjalankan proyek

### 1. Clone repository

```bash
git clone https://github.com/rvaansz/lostfound-app.git
cd lostfound-app
```

### 2. Jalankan backend

```bash
cd backend
composer install
cp .env.example .env          # PowerShell: copy .env.example .env
php artisan key:generate
```

Buat database kosong bernama `lostfound` (lewat phpMyAdmin, atau `CREATE DATABASE lostfound CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;`). Lalu pastikan pengaturan database di `backend/.env` sesuai:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=lostfound
DB_USERNAME=root
DB_PASSWORD=
```

Jalankan migrasi dan data awal (kategori, lokasi, dan satu akun admin), siapkan penyimpanan foto, lalu jalankan server:

```bash
php artisan migrate --seed
php artisan storage:link
php artisan serve
```

Server berjalan di `http://localhost:8000`. Untuk memeriksanya, buka `http://localhost:8000/up`. Endpoint API ada di `http://localhost:8000/api` (lihat [docs/api.md](docs/api.md)). Setiap request ke API harus membawa header `Accept: application/json`.

### 3. Jalankan aplikasi mobile

Dengan backend yang sudah berjalan:

```bash
cd mobile
flutter pub get
flutter run
```

Pada emulator Android, aplikasi memakai alamat `http://10.0.2.2:8000/api` (alamat khusus emulator untuk menjangkau `localhost` komputer), sehingga tidak perlu pengaturan tambahan.

### Menjalankan di HP fisik

HP dan komputer harus berada di jaringan yang sama. Jalankan backend agar dapat diakses dari jaringan:

```bash
php artisan serve --host=0.0.0.0
```

Lalu jalankan aplikasi dengan alamat IP komputer:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api
```

Ganti `192.168.1.10` dengan alamat IP komputer kamu.

## Database

Script SQL lengkap (struktur tabel, data master, akun uji, dan data contoh) tersedia di [database/lostfound.sql](database/lostfound.sql) dan dapat diimpor langsung melalui phpMyAdmin tanpa menjalankan migrasi atau seeder.

Jika ingin membangun ulang database dari awal lewat Laravel:

```bash
cd backend
php artisan migrate:fresh --seed
php artisan db:seed --class=DemoDataSeeder
```

### Akun uji

Semua akun di bawah menggunakan password `password`.

| Email | Peran | Sumber |
| --- | --- | --- |
| `admin@lostfound.test` | Admin | `DatabaseSeeder` |
| `budi@lostfound.test` | Mahasiswa | `DemoDataSeeder` |
| `sari@lostfound.test` | Mahasiswa | `DemoDataSeeder` |
| `rina@lostfound.test` | Mahasiswa | `DemoDataSeeder` |
| `dimas@lostfound.test` | Mahasiswa | `DemoDataSeeder` |

### Data contoh (untuk demo)

`DemoDataSeeder` mengisi 12 laporan (7 penemuan dan 5 kehilangan) beserta empat klaim pada berbagai status (menunggu, disetujui, dan ditolak) agar alur verifikasi dapat langsung dicoba setelah impor SQL.

## Alur klaim dan status laporan

- Klaim hanya bisa diajukan pada laporan **penemuan**.
- Klaim diperiksa oleh pelapor penemuan (yang memegang barang) atau admin.
- Pengaju tidak boleh mengklaim laporannya sendiri.

| Kejadian | Status klaim | Status laporan |
|---|---|---|
| Laporan penemuan dibuat | - | Terbuka |
| Ada yang mengajukan klaim | Menunggu | Dalam verifikasi |
| Klaim ditolak dan tidak ada klaim lain yang menunggu | Ditolak | Terbuka |
| Klaim disetujui | Disetujui (klaim lain yang menunggu otomatis ditolak) | Selesai |

## Dokumentasi

- [Rancangan database (ERD)](docs/erd.md)
- [Dokumentasi API](docs/api.md)

## Pengujian

```bash
cd mobile && flutter test        # unit test dan widget test
cd backend && php artisan test   # feature test API
```

Strategi, cakupan, dan hasil pengujian ada di [docs/testing.md](docs/testing.md).

## Konvensi commit

Riwayat commit memakai format [Conventional Commits](https://www.conventionalcommits.org/) dan dikerjakan bertahap per fitur:

| Awalan | Dipakai untuk |
|---|---|
| `feat:` | Fitur baru |
| `fix:` | Perbaikan bug |
| `refactor:` | Merapikan kode tanpa mengubah perilaku |
| `docs:` | Dokumentasi |
| `chore:` | Konfigurasi, dependensi, dan pekerjaan pendukung |

## Keterbatasan

- Selama pengembangan lokal, komunikasi memakai HTTP tanpa enkripsi (lalu lintas teks biasa diizinkan di Android). Untuk produksi, API harus memakai HTTPS.
- Foto bukti klaim disimpan di penyimpanan publik, sehingga dapat dibuka oleh siapa pun yang mengetahui URL-nya.
- Token autentikasi tidak memiliki masa berlaku dan baru tidak berlaku setelah keluar.
- Belum ada notifikasi. Perubahan status klaim terlihat setelah membuka atau memuat ulang layar terkait.
- Keputusan menyetujui klaim sepenuhnya bergantung pada penilaian penemu atau admin.

## Penulis

| Daniel Revanka Ardianto Putra | 24051214170 | Sistem Informasi Kelas 2024E | Project UAS Mata Kuliah Pemrograman Aplikasi Bergerak |