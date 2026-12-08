-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Waktu pembuatan: 08 Des 2026 pada 12.42
-- Versi server: 10.11.19-MariaDB
-- Versi PHP: 8.5.13

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Basis data: `lostfound`
--
CREATE DATABASE IF NOT EXISTS `lostfound` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `lostfound`;

-- --------------------------------------------------------

--
-- Struktur dari tabel `cache`
--

DROP TABLE IF EXISTS `cache`;
CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` bigint(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `cache_locks`
--

DROP TABLE IF EXISTS `cache_locks`;
CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` bigint(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `claims`
--

DROP TABLE IF EXISTS `claims`;
CREATE TABLE `claims` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `item_id` bigint(20) UNSIGNED NOT NULL,
  `claimant_id` bigint(20) UNSIGNED NOT NULL,
  `proof_description` text NOT NULL,
  `proof_photo` varchar(255) DEFAULT NULL,
  `status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  `verified_by` bigint(20) UNSIGNED DEFAULT NULL,
  `verifier_note` text DEFAULT NULL,
  `verified_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `claims`
--

INSERT INTO `claims` (`id`, `item_id`, `claimant_id`, `proof_description`, `proof_photo`, `status`, `verified_by`, `verifier_note`, `verified_at`, `created_at`, `updated_at`) VALUES
(1, 1, 3, 'Di dalam dompet ada KTM atas nama Sari Wulandari dan kartu ATM berwarna biru.', NULL, 'pending', NULL, NULL, NULL, '2026-12-06 09:15:00', '2026-12-06 09:15:00'),
(2, 1, 4, 'Dompet pemberian ayah. Di bagian dalam ada foto keluarga dan beberapa struk fotokopi.', NULL, 'pending', NULL, NULL, NULL, '2026-12-06 13:15:00', '2026-12-06 13:15:00'),
(3, 3, 4, 'Berisi folder TugasPAM dan beberapa file laporan berformat docx dengan nama depan Rina.', NULL, 'approved', 5, 'Isi folder dan nama file sesuai penjelasan.', '2026-12-02 14:20:00', '2026-12-02 11:20:00', '2026-12-02 14:20:00'),
(4, 3, 2, 'Flashdisk saya berisi kumpulan materi kuliah semester lalu.', NULL, 'rejected', 5, 'Barang sudah diserahkan kepada pemilik lain', '2026-12-02 18:20:00', '2026-12-02 15:20:00', '2026-12-02 18:20:00'),
(5, 4, 5, 'Tas ransel biru dengan banyak kantong di bagian depan.', NULL, 'rejected', 4, 'Ciri yang disebutkan tidak sesuai dengan barang yang ditemukan.', '2026-12-05 15:05:00', '2026-12-05 12:05:00', '2026-12-05 15:05:00'),
(6, 7, 2, 'Earphone merek lokal dengan case putih. Ada goresan kecil di tutup case dan stiker huruf B.', NULL, 'pending', NULL, NULL, NULL, '2026-12-07 11:50:00', '2026-12-07 11:50:00');

-- --------------------------------------------------------

--
-- Struktur dari tabel `failed_jobs`
--

DROP TABLE IF EXISTS `failed_jobs`;
CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` varchar(255) NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `items`
--

DROP TABLE IF EXISTS `items`;
CREATE TABLE `items` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `category_id` bigint(20) UNSIGNED NOT NULL,
  `location_id` bigint(20) UNSIGNED NOT NULL,
  `type` enum('lost','found') NOT NULL,
  `name` varchar(255) NOT NULL,
  `description` text NOT NULL,
  `photo` varchar(255) DEFAULT NULL,
  `event_date` date NOT NULL,
  `event_time` time DEFAULT NULL,
  `status` enum('open','in_verification','completed') NOT NULL DEFAULT 'open',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `items`
--

INSERT INTO `items` (`id`, `user_id`, `category_id`, `location_id`, `type`, `name`, `description`, `photo`, `event_date`, `event_time`, `status`, `created_at`, `updated_at`) VALUES
(1, 2, 1, 1, 'found', 'Dompet kulit hitam', 'Ditemukan di meja baca lantai 2 dekat jendela. Dompet kulit warna hitam, kondisi masih baik.', NULL, '2026-12-06', '10:15:00', 'in_verification', '2026-12-06 04:15:00', '2026-12-06 04:15:00'),
(2, 3, 3, 5, 'found', 'Kunci motor Honda', 'Kunci motor dengan gantungan karakter kecil, tergeletak di dekat pos satpam parkiran.', NULL, '2026-12-07', '16:40:00', 'open', '2026-12-07 10:40:00', '2026-12-07 10:40:00'),
(3, 5, 6, 6, 'found', 'Flashdisk Sandisk 32GB', 'Tertinggal di komputer nomor 7 setelah praktikum selesai.', NULL, '2026-12-02', '13:20:00', 'completed', '2026-12-02 07:20:00', '2026-12-02 07:20:00'),
(4, 4, 4, 2, 'found', 'Tas ransel biru navy', 'Ditemukan di bangku kantin dekat kasir, dalam keadaan tertutup.', NULL, '2026-12-05', '12:05:00', 'open', '2026-12-05 06:05:00', '2026-12-05 06:05:00'),
(5, 2, 5, 4, 'found', 'Kartu mahasiswa KTM', 'Ditemukan di lorong depan ruang kuliah. Nama pemilik tidak ditulis di sini, sebutkan nama dan NIM saat mengajukan klaim.', NULL, '2026-12-07', '08:30:00', 'open', '2026-12-07 02:30:00', '2026-12-07 02:30:00'),
(6, 3, 7, 3, 'found', 'Jaket hoodie abu-abu', 'Tertinggal di serambi masjid setelah salat Asar.', NULL, '2026-12-04', '16:10:00', 'open', '2026-12-04 10:10:00', '2026-12-04 10:10:00'),
(7, 5, 6, 1, 'found', 'Earphone TWS putih', 'Ditemukan di rak buku bagian referensi, lengkap dengan case pengisi daya.', NULL, '2026-12-07', '14:50:00', 'in_verification', '2026-12-07 08:50:00', '2026-12-07 08:50:00'),
(8, 4, 2, 2, 'lost', 'HP Samsung A14 hitam', 'Hilang setelah makan siang. Memakai casing bening dengan stiker bunga di bagian belakang.', NULL, '2026-12-06', '12:30:00', 'open', '2026-12-06 06:30:00', '2026-12-06 06:30:00'),
(9, 5, 1, 3, 'lost', 'Dompet coklat tua', 'Tertinggal di rak sepatu setelah salat Zuhur. Ukuran kecil, bahan kulit sintetis.', NULL, '2026-12-03', '12:15:00', 'open', '2026-12-03 06:15:00', '2026-12-03 06:15:00'),
(10, 3, 6, 6, 'lost', 'Charger laptop Asus', 'Charger 65W dengan kabel yang dililit selotip hitam di dekat colokan.', NULL, '2026-12-05', '15:00:00', 'open', '2026-12-05 09:00:00', '2026-12-05 09:00:00'),
(11, 2, 8, 4, 'lost', 'Botol minum hijau', 'Botol minum plastik warna hijau ukuran 750 ml, tertinggal di meja kuliah baris belakang.', NULL, '2026-12-06', '09:45:00', 'open', '2026-12-06 03:45:00', '2026-12-06 03:45:00'),
(12, 4, 8, 1, 'lost', 'Kacamata bingkai hitam', 'Kacamata minus dengan bingkai hitam tebal, kemungkinan tertinggal di area diskusi.', NULL, '2026-12-01', '11:00:00', 'open', '2026-12-01 05:00:00', '2026-12-01 05:00:00');

-- --------------------------------------------------------

--
-- Struktur dari tabel `item_categories`
--

DROP TABLE IF EXISTS `item_categories`;
CREATE TABLE `item_categories` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `item_categories`
--

INSERT INTO `item_categories` (`id`, `name`, `created_at`, `updated_at`) VALUES
(1, 'Dompet', '2026-12-08 11:35:11', '2026-12-08 11:35:11'),
(2, 'HP', '2026-12-08 11:35:11', '2026-12-08 11:35:11'),
(3, 'Kunci', '2026-12-08 11:35:11', '2026-12-08 11:35:11'),
(4, 'Tas', '2026-12-08 11:35:11', '2026-12-08 11:35:11'),
(5, 'Dokumen', '2026-12-08 11:35:11', '2026-12-08 11:35:11'),
(6, 'Elektronik', '2026-12-08 11:35:11', '2026-12-08 11:35:11'),
(7, 'Pakaian', '2026-12-08 11:35:11', '2026-12-08 11:35:11'),
(8, 'Lainnya', '2026-12-08 11:35:11', '2026-12-08 11:35:11');

-- --------------------------------------------------------

--
-- Struktur dari tabel `jobs`
--

DROP TABLE IF EXISTS `jobs`;
CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` smallint(5) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `job_batches`
--

DROP TABLE IF EXISTS `job_batches`;
CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `locations`
--

DROP TABLE IF EXISTS `locations`;
CREATE TABLE `locations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `locations`
--

INSERT INTO `locations` (`id`, `name`, `description`, `created_at`, `updated_at`) VALUES
(1, 'Perpustakaan', NULL, '2026-12-08 11:35:11', '2026-12-08 11:35:11'),
(2, 'Kantin', NULL, '2026-12-08 11:35:11', '2026-12-08 11:35:11'),
(3, 'Masjid', NULL, '2026-12-08 11:35:11', '2026-12-08 11:35:11'),
(4, 'Gedung Kuliah', NULL, '2026-12-08 11:35:11', '2026-12-08 11:35:11'),
(5, 'Parkiran', NULL, '2026-12-08 11:35:11', '2026-12-08 11:35:11'),
(6, 'Lab Komputer', NULL, '2026-12-08 11:35:11', '2026-12-08 11:35:11');

-- --------------------------------------------------------

--
-- Struktur dari tabel `migrations`
--

DROP TABLE IF EXISTS `migrations`;
CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_11_26_033625_create_item_categories_table', 1),
(5, '2026_11_26_033642_create_locations_table', 1),
(6, '2026_11_26_033658_create_items_table', 1),
(7, '2026_11_26_033715_create_claims_table', 1),
(8, '2026_11_26_051221_create_personal_access_tokens_table', 1);

-- --------------------------------------------------------

--
-- Struktur dari tabel `password_reset_tokens`
--

DROP TABLE IF EXISTS `password_reset_tokens`;
CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `personal_access_tokens`
--

DROP TABLE IF EXISTS `personal_access_tokens`;
CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `name` text NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `sessions`
--

DROP TABLE IF EXISTS `sessions`;
CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `users`
--

DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `nim` varchar(255) DEFAULT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `role` varchar(255) NOT NULL DEFAULT 'user',
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `nim`, `phone`, `role`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 'Admin LostFound', 'admin@lostfound.test', NULL, NULL, 'admin', NULL, '$2y$12$3v/zo/yTQiHK3IkZaBAgu.aR9JMtwIBigq5z2amTTfEqWVD8Itere', NULL, '2026-12-08 11:35:12', '2026-12-08 11:35:12'),
(2, 'Budi Santoso', 'budi@lostfound.test', '24999001', '081200000001', 'user', NULL, '$2y$12$y7mYZvGeTY8IYTK7Z/KuEuX5Xo0EIAe2NejqbtwZJMrNJXRiCUW1O', NULL, '2026-12-08 11:36:26', '2026-12-08 11:36:26'),
(3, 'Sari Wulandari', 'sari@lostfound.test', '24999002', '081200000002', 'user', NULL, '$2y$12$y7mYZvGeTY8IYTK7Z/KuEuX5Xo0EIAe2NejqbtwZJMrNJXRiCUW1O', NULL, '2026-12-08 11:36:26', '2026-12-08 11:36:26'),
(4, 'Rina Pratama', 'rina@lostfound.test', '24999003', '081200000003', 'user', NULL, '$2y$12$y7mYZvGeTY8IYTK7Z/KuEuX5Xo0EIAe2NejqbtwZJMrNJXRiCUW1O', NULL, '2026-12-08 11:36:26', '2026-12-08 11:36:26'),
(5, 'Dimas Nugroho', 'dimas@lostfound.test', '24999004', '081200000004', 'user', NULL, '$2y$12$y7mYZvGeTY8IYTK7Z/KuEuX5Xo0EIAe2NejqbtwZJMrNJXRiCUW1O', NULL, '2026-12-08 11:36:26', '2026-12-08 11:36:26');

--
-- Indeks untuk tabel yang dibuang
--

--
-- Indeks untuk tabel `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_expiration_index` (`expiration`);

--
-- Indeks untuk tabel `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_locks_expiration_index` (`expiration`);

--
-- Indeks untuk tabel `claims`
--
ALTER TABLE `claims`
  ADD PRIMARY KEY (`id`),
  ADD KEY `claims_item_id_foreign` (`item_id`),
  ADD KEY `claims_claimant_id_foreign` (`claimant_id`),
  ADD KEY `claims_verified_by_foreign` (`verified_by`);

--
-- Indeks untuk tabel `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`),
  ADD KEY `failed_jobs_connection_queue_failed_at_index` (`connection`,`queue`,`failed_at`);

--
-- Indeks untuk tabel `items`
--
ALTER TABLE `items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `items_user_id_foreign` (`user_id`),
  ADD KEY `items_category_id_foreign` (`category_id`),
  ADD KEY `items_location_id_foreign` (`location_id`),
  ADD KEY `items_type_status_index` (`type`,`status`),
  ADD KEY `items_event_date_index` (`event_date`);

--
-- Indeks untuk tabel `item_categories`
--
ALTER TABLE `item_categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `item_categories_name_unique` (`name`);

--
-- Indeks untuk tabel `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indeks untuk tabel `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `locations`
--
ALTER TABLE `locations`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `locations_name_unique` (`name`);

--
-- Indeks untuk tabel `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indeks untuk tabel `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  ADD KEY `personal_access_tokens_expires_at_index` (`expires_at`);

--
-- Indeks untuk tabel `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indeks untuk tabel `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`),
  ADD UNIQUE KEY `users_nim_unique` (`nim`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `claims`
--
ALTER TABLE `claims`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT untuk tabel `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `items`
--
ALTER TABLE `items`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT untuk tabel `item_categories`
--
ALTER TABLE `item_categories`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT untuk tabel `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `locations`
--
ALTER TABLE `locations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT untuk tabel `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT untuk tabel `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Ketidakleluasaan untuk tabel pelimpahan (Dumped Tables)
--

--
-- Ketidakleluasaan untuk tabel `claims`
--
ALTER TABLE `claims`
  ADD CONSTRAINT `claims_claimant_id_foreign` FOREIGN KEY (`claimant_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `claims_item_id_foreign` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `claims_verified_by_foreign` FOREIGN KEY (`verified_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `items`
--
ALTER TABLE `items`
  ADD CONSTRAINT `items_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `item_categories` (`id`),
  ADD CONSTRAINT `items_location_id_foreign` FOREIGN KEY (`location_id`) REFERENCES `locations` (`id`),
  ADD CONSTRAINT `items_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
