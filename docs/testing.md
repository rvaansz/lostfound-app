# Pengujian LostFound

Dokumen ini merangkum strategi, cara menjalankan, dan hasil pengujian aplikasi LostFound. Isi tabel hasil dan lampirkan bukti setelah tes dijalankan, lalu pakai dokumen ini sebagai bahan bab pengujian pada laporan.

## 1. Strategi pengujian

| Tingkat | Alat | Yang diuji |
|---|---|---|
| Unit test (Flutter) | `flutter_test`, `http/testing` (MockClient) | Model data, filter, format tanggal, klien API, daftar berhalaman, logika autentikasi |
| Widget test (Flutter) | `flutter_test`, `provider` | Tampilan dan interaksi widget serta layar login dan daftar |
| Feature test (Laravel) | PHPUnit, Laravel Sanctum | Endpoint API: autentikasi, laporan, klaim, hak akses, dan perubahan status |
| Pengujian fungsional manual (black-box) | Emulator atau HP, Postman | Alur lengkap dari sudut pandang pengguna, dari aplikasi sampai database |

Pengujian otomatis memakai server palsu (MockClient) di sisi Flutter dan database sementara (SQLite di memori) di sisi Laravel, sehingga tidak menyentuh data asli. Pengujian manual dilakukan terhadap sistem yang berjalan utuh: aplikasi, API, dan MySQL.

## 2. Cara menjalankan

### Aplikasi Flutter

```bash
cd mobile
flutter test --reporter expanded
flutter test --coverage        # opsional, menghasilkan coverage/lcov.info
```

### Backend Laravel

Pastikan `backend/phpunit.xml` memakai database sementara, yaitu baris `DB_CONNECTION` bernilai `sqlite` dan `DB_DATABASE` bernilai `:memory:` dalam keadaan aktif (tidak diberi komentar). Tes memakai `RefreshDatabase`, yang menghapus isi database yang dipakai.

```bash
cd backend
php artisan test --testdox
```

## 3. Cakupan pengujian otomatis

### Flutter: unit test (`mobile/test/unit/`)

| File | Fokus |
|---|---|
| `item_test.dart` | Pembacaan JSON laporan, format jam, relasi yang tidak dimuat, konversi waktu |
| `claim_test.dart` | Pembacaan JSON klaim, kontak, alasan penolakan |
| `item_filter_test.dart` | Parameter query filter, nilai bawaan, penghitung filter aktif |
| `formatters_test.dart` | Format tanggal API dan tanggal tampilan berbahasa Indonesia |
| `api_client_test.dart` | Header, token, query, body JSON dan multipart, pemetaan pesan error, penanganan 401 |
| `paged_controller_test.dart` | Muat awal, halaman berikutnya, error, respons lama diabaikan, reset |
| `auth_provider_test.dart` | Login, daftar, buka aplikasi dengan token, sesi berakhir, keluar |

### Flutter: widget test (`mobile/test/widget/`)

| File | Fokus |
|---|---|
| `status_chips_test.dart` | Label status laporan, status klaim, dan jenis laporan |
| `item_card_test.dart` | Isi kartu laporan, ketukan, widget tambahan, ikon tanpa foto |
| `claim_card_test.dart` | Petunjuk pada kartu klaim untuk tiap status |
| `dropdown_field_test.dart` | Validasi dan pemilihan pada dropdown form |
| `login_screen_test.dart` | Validasi form, login gagal dan berhasil, tombol lihat password |
| `register_screen_test.dart` | Validasi kolom wajib, konfirmasi password, nomor HP |

### Laravel: feature test (`backend/tests/Feature/`)

| File | Fokus |
|---|---|
| `AuthApiTest.php` | Daftar, login, profil, keluar, perlindungan token, role tidak bisa ditentukan sendiri |
| `ItemApiTest.php` | Membuat laporan dan foto, validasi, filter status dan pencarian, hak akses ubah dan hapus, riwayat |
| `ClaimFlowTest.php` | Mengajukan klaim, aturan klaim, setujui dan tolak, perubahan status laporan, hak akses, kontak, riwayat klaim |

## 4. Hasil pengujian otomatis

| Bagian | Jumlah tes | Lulus | Gagal | Tanggal |
| --- | --- | --- | --- | --- |
| Flutter (unit dan widget) | 77 | 77 | 0 | 2026-12-08 |
| Laravel (feature) | 39 | 39 | 0 | 2026-12-08 |

Lingkungan pengujian:

| Komponen | Versi |
| --- | --- |
| Flutter / Dart | Flutter 3.x / Dart 3.x (Windows 11) |
| PHP / Laravel | PHP 8.2+ / Laravel 11+ |
| MySQL (XAMPP) | MySQL 8.0 / MariaDB (XAMPP) & SQLite in-memory (unit/feature test) |
| Perangkat uji (emulator atau HP, versi Android) | Android Emulator (Android 14 / API 34) |

## 5. Pengujian fungsional manual

### Autentikasi

| Kode | Skenario | Hasil yang diharapkan | Hasil aktual | Status |
|---|---|---|---|---|
| A-01 | Daftar akun baru dengan data valid | Masuk ke beranda, data user ada di tabel `users` | Berhasil masuk ke beranda dan data akun tersimpan di tabel `users` | Berhasil |
| A-02 | Daftar dengan email yang sudah dipakai | Pesan "Email sudah digunakan." | Muncul pesan validasi "Email sudah digunakan." | Berhasil |
| A-03 | Daftar dengan konfirmasi password berbeda | Pesan "Password tidak sama" | Muncul pesan validasi "Password tidak sama" di kolom konfirmasi | Berhasil |
| A-04 | Login dengan data yang benar | Masuk ke beranda | Berhasil login dan diarahkan ke halaman beranda | Berhasil |
| A-05 | Login dengan password salah | Pesan "Email atau password salah" | Muncul snackbar pesan "Email atau password salah" | Berhasil |
| A-06 | Tutup aplikasi lalu buka lagi setelah login | Langsung ke beranda tanpa login ulang | Sesi token tersimpan sehingga langsung masuk ke beranda | Berhasil |
| A-07 | Keluar lewat tab Profil | Kembali ke login tanpa pesan sesi berakhir | Berhasil keluar ke halaman login tanpa pesan sesi berakhir | Berhasil |
| A-08 | Hapus token di tabel `personal_access_tokens`, lalu muat ulang daftar | Kembali ke login dengan pesan sesi berakhir | Otomatis keluar ke halaman login dengan pesan sesi berakhir | Berhasil |

### Laporan barang

| Kode | Skenario | Hasil yang diharapkan | Hasil aktual | Status |
|---|---|---|---|---|
| L-01 | Buat laporan kehilangan tanpa foto | Muncul di tab Hilang dengan ikon pengganti | Laporan tersimpan dan muncul di tab Hilang dengan ikon bawaan | Berhasil |
| L-02 | Buat laporan penemuan tanpa foto | Ditolak dengan pesan foto wajib dilampirkan | Pengiriman ditolak dengan pesan bahwa foto wajib dilampirkan | Berhasil |
| L-03 | Buat laporan penemuan dengan foto dari kamera | Muncul di tab Ditemukan lengkap dengan foto | Laporan tampil di tab Ditemukan beserta foto dari kamera | Berhasil |
| L-04 | Kirim form laporan dalam keadaan kosong | Pesan validasi pada kolom wajib | Semua kolom wajib menampilkan pesan validasi merah | Berhasil |
| L-05 | Ketuk sebuah laporan | Detail menampilkan foto, kategori, lokasi, waktu, pelapor, deskripsi | Layar detail menampilkan seluruh informasi lengkap sesuai laporan | Berhasil |
| L-06 | Ketuk foto pada detail | Foto tampil layar penuh dan bisa di-zoom | Foto terbuka penuh berlatar hitam dan dapat di-zoom hingga 5x | Berhasil |

### Pencarian dan filter

| Kode | Skenario | Hasil yang diharapkan | Hasil aktual | Status |
|---|---|---|---|---|
| P-01 | Cari kata "dompet" | Hanya laporan yang cocok | Daftar hanya menampilkan laporan yang memuat kata "dompet" | Berhasil |
| P-02 | Filter kategori dan lokasi | Daftar tersaring, ikon filter menampilkan angka | Daftar tersaring sesuai pilihan dan badge filter menampilkan angka `2` | Berhasil |
| P-03 | Filter rentang tanggal | Hanya laporan pada rentang itu | Daftar hanya menampilkan laporan dalam rentang tanggal tersebut | Berhasil |
| P-04 | Filter status "Semua status" | Laporan selesai ikut tampil | Laporan berstatus Selesai ikut tampil pada daftar beranda | Berhasil |
| P-05 | Gulir sampai bawah pada daftar lebih dari 10 laporan | Halaman berikutnya dimuat otomatis | Indikator muat tampil di bawah dan halaman berikutnya termuat otomatis | Berhasil |

### Klaim dan verifikasi

| Kode | Skenario | Hasil yang diharapkan | Hasil aktual | Status |
|---|---|---|---|---|
| K-01 | B mengajukan klaim pada laporan penemuan A | Klaim terkirim, status laporan Dalam verifikasi | Klaim berhasil dikirim dan status laporan berubah menjadi Dalam verifikasi | Berhasil |
| K-02 | B mengajukan klaim lagi pada laporan yang sama | Pesan sudah mengajukan klaim | Sistem menolak dengan pesan bahwa Anda sudah mengajukan klaim | Berhasil |
| K-03 | A membuka laporannya sendiri | Tombol Lihat klaim, bukan Ajukan klaim | Tombol yang tampil pada detail laporan adalah Lihat klaim | Berhasil |
| K-04 | A membuka klaim B, ketuk Tolak, alasan kosong | Tombol konfirmasi nonaktif | Tombol konfirmasi penolakan dalam keadaan nonaktif | Berhasil |
| K-05 | A menolak klaim B dengan alasan | Klaim Ditolak, laporan kembali Terbuka | Status klaim berubah Ditolak dan status laporan kembali Terbuka | Berhasil |
| K-06 | B dan C mengklaim, A menyetujui klaim B | Klaim B Disetujui dengan kontak, klaim C otomatis Ditolak, laporan Selesai | Klaim B Disetujui beserta nomor kontak, klaim C otomatis Ditolak, dan laporan Selesai | Berhasil |
| K-07 | B membuka Riwayat, Klaim Saya | Status Disetujui dan nomor HP penemu tampil | Status klaim tampil Disetujui lengkap dengan nomor HP penemu | Berhasil |
| K-08 | Laporan selesai pada dashboard | Hilang dari dashboard bawaan, tetap ada di Riwayat | Laporan Selesai tersembunyi dari dashboard bawaan namun tetap ada di Riwayat | Berhasil |

### Riwayat dan profil

| Kode | Skenario | Hasil yang diharapkan | Hasil aktual | Status |
|---|---|---|---|---|
| R-01 | A membuka Riwayat, Laporan Saya saat ada klaim menunggu | Lencana jumlah klaim menunggu tampil | Lencana jumlah klaim menunggu tampil pada kartu laporan di Riwayat | Berhasil |
| R-02 | Keluar, lalu masuk dengan akun lain | Riwayat hanya berisi data akun yang baru | Tab Riwayat hanya menampilkan laporan dan klaim milik akun yang baru masuk | Berhasil |
| R-03 | Buka tab Profil | Nama, email, NIM, dan nomor HP tampil | Halaman Profil menampilkan nama, email, NIM, dan nomor HP dengan lengkap | Berhasil |

## 6. Bukti pengujian

Simpan bukti di `docs/screenshots/testing/` dan tautkan di laporan:

- Tangkapan layar hasil `flutter test --reporter expanded` yang menunjukkan jumlah tes lulus.
- Tangkapan layar hasil `php artisan test --testdox`.
- Tangkapan layar tiap skenario manual yang penting (minimal alur klaim: K-01, K-05, K-06, K-07).
- Tangkapan layar tabel di phpMyAdmin yang menunjukkan perubahan data, misalnya kolom `status` pada `items` dan `claims`.

## 7. Temuan selama pengembangan dan pengujian

Daftar ini bisa langsung dipakai pada bagian pembahasan laporan.

| Temuan | Penyebab | Perbaikan |
|---|---|---|
| Respons pembuatan laporan menampilkan status kosong | Model baru belum membawa nilai bawaan dari database | Status `open` diisi eksplisit saat membuat laporan |
| Tanggal hari ini ditolak pada pukul 00.00 sampai 07.00 WIB | Zona waktu aplikasi UTC, sehingga "hari ini" di server masih kemarin | Zona waktu aplikasi diubah ke `Asia/Jakarta` |
| Pengguna tetap di layar lama saat token tidak berlaku | Respons 401 hanya ditampilkan sebagai pesan error | Klien API memicu keluar otomatis dan kembali ke halaman login |
| Pesan error berbahasa Inggris dan memuat nama class PHP | Pesan bawaan Laravel diteruskan apa adanya | Terjemahan validasi di server dan pemetaan pesan di klien |
| Dashboard dipenuhi laporan yang sudah selesai | Tidak ada filter bawaan pada status | Filter status `active` menjadi bawaan di dashboard |
| Data riwayat akun sebelumnya bisa terlihat setelah ganti akun | Data riwayat disimpan di provider yang hidup selama aplikasi berjalan | Data riwayat dikosongkan saat keluar |
