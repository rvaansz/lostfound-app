# Desain Antarmuka LostFound

Dokumen ini merangkum keputusan desain tampilan aplikasi. Isinya bisa dipakai pada bagian perancangan antarmuka di laporan.

## 1. Prinsip desain

| Prinsip | Penerapan |
|---|---|
| Cepat dipahami | Beranda langsung menampilkan sapaan, pencarian, pilihan Hilang atau Ditemukan, dan kategori. Pengguna bisa mencari barang tanpa membuka menu lain |
| Visual lebih dulu | Foto barang menjadi bagian terbesar pada kartu dan layar detail, karena orang mengenali barang dari gambarnya |
| Terasa hidup | Animasi masuk bertahap, transisi halaman halus, foto yang bergeser mulus dari kartu ke detail, dan kerangka (skeleton) saat memuat |
| Nyaman di mana saja | Tema terang dan gelap, bisa mengikuti sistem atau dipilih manual dari tab Profil |
| Konsisten | Satu sistem warna, sudut membulat, tinggi tombol, dan gaya label berwarna di seluruh layar |

## 2. Sistem desain

| Elemen | Keputusan |
|---|---|
| Warna utama | Ungu `#6C5CE7` sebagai warna benih skema warna Material 3, dengan gradasi ungu ke biru `#3D8BFD` untuk header dan avatar |
| Tipografi | Plus Jakarta Sans (bobot 400 sampai 800), judul tebal agar mudah dipindai |
| Bentuk | Kartu bersudut 24, tombol berbentuk kapsul, kolom isian bersudut 16, panel bawah bersudut 28 sampai 32 |
| Kartu | Tanpa bayangan, dengan garis tepi tipis, sehingga tampak ringan di kedua tema |
| Label | Warna menunjukkan makna: hijau (terbuka atau disetujui), oranye (menunggu), merah (hilang atau ditolak), biru (ditemukan), abu-abu (selesai). Setiap label memakai ikon sehingga tidak hanya bergantung pada warna |
| Navigasi | Bottom navigation tiga tab (Beranda, Riwayat, Profil), label hanya pada tab aktif |

## 3. Gerak dan transisi

| Elemen | Perilaku |
|---|---|
| Perpindahan halaman | Fade dan geser halus dari bawah (300 ms, kurva ease-out) untuk semua halaman |
| Perpindahan tab | Cross-fade dengan geser sangat kecil, semua tab tetap hidup sehingga posisi gulir dan data tidak hilang |
| Foto barang | Animasi hero dari kartu ke layar detail, dan efek muncul halus saat gambar selesai dimuat |
| Daftar | Item muncul bertahap (fade dan geser) dengan jeda 60 ms antaritem, dan tidak beranimasi ulang saat digulir |
| Memuat data | Kerangka berkilau (shimmer) yang bentuknya meniru kartu asli, bukan indikator putar |
| Pilihan Hilang atau Ditemukan | Penanda berbentuk pil yang bergeser dengan animasi, warna teks ikut berubah halus |
| Tombol Lapor | Menyingkir saat menggulir ke bawah dan muncul lagi saat menggulir ke atas, agar tidak menutupi isi |

## 4. Komponen utama

| Layar | Ciri desain |
|---|---|
| Masuk dan daftar | Header gradasi dengan logo, panel putih membulat di bawahnya, kolom isian berikon, elemen masuk bertahap |
| Beranda | Sapaan dengan avatar gradasi, kolom pencarian, pilihan Hilang atau Ditemukan, deretan kategori yang bisa digeser, dan kartu laporan besar berfoto |
| Detail barang | Foto lebar yang bisa di-zoom, panel konten membulat yang menimpa foto, ringkasan informasi berikon, dan tombol aksi tetap di bagian bawah |
| Riwayat | Dua tab berbentuk pil (Laporan Saya dan Klaim Saya), lencana jumlah klaim menunggu, dan petunjuk status pada kartu klaim |
| Profil | Kartu gradasi berisi identitas, data kontak, dan pemilih tema Sistem, Terang, atau Gelap |

## 5. Aksesibilitas dan kenyamanan

- Teks pada label dan tombol memakai kontras yang disesuaikan untuk tema gelap.
- Area ketuk tombol dan chip berukuran sedikit di atas 40 dp.
- Status tidak hanya dibedakan oleh warna, tetapi juga oleh ikon dan teks.
- Pesan kesalahan dan petunjuk berbahasa Indonesia.
- Pemilih tanggal dan jam berbahasa Indonesia.
