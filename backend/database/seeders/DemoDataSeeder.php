<?php

namespace Database\Seeders;

use App\Models\Claim;
use App\Models\Item;
use App\Models\ItemCategory;
use App\Models\Location;
use App\Models\User;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;

/**
 * Data contoh untuk demo: akun pengguna, laporan kehilangan dan penemuan,
 * serta klaim dalam berbagai status.
 *
 * Jalankan: php artisan db:seed --class=DemoDataSeeder
 *
 * Aman dijalankan berulang kali (tidak membuat data ganda).
 * Jangan dijalankan di lingkungan produksi.
 *
 * Foto contoh bersifat opsional. Letakkan file JPG di
 * database/seeders/demo-photos/ dengan nama demo-{slug nama barang}.jpg,
 * misalnya demo-dompet-kulit-hitam.jpg. Barang tanpa file foto tampil tanpa gambar.
 */
class DemoDataSeeder extends Seeder
{
    public function run(): void
    {
        Model::unguarded(function () {
            $users = $this->createUsers();
            $this->createItemsAndClaims($users);
        });
    }

    /** @return array<string, User> */
    private function createUsers(): array
    {
        $password = Hash::make('password');

        $data = [
            'budi'  => ['Budi Santoso',   '24999001', 'budi@lostfound.test',  '081200000001'],
            'sari'  => ['Sari Wulandari', '24999002', 'sari@lostfound.test',  '081200000002'],
            'rina'  => ['Rina Pratama',   '24999003', 'rina@lostfound.test',  '081200000003'],
            'dimas' => ['Dimas Nugroho',  '24999004', 'dimas@lostfound.test', '081200000004'],
        ];

        $users = [];
        foreach ($data as $key => [$name, $nim, $email, $phone]) {
            $users[$key] = User::firstOrCreate(
                ['email' => $email],
                [
                    'name'     => $name,
                    'nim'      => $nim,
                    'phone'    => $phone,
                    'password' => $password,
                    'role'     => 'user',
                ]
            );
        }

        return $users;
    }

    /** @param array<string, User> $u */
    private function createItemsAndClaims(array $u): void
    {
        // ---- Laporan penemuan ------------------------------------------------

        // Dua klaim menunggu: tampil sebagai "2 klaim menunggu" di riwayat Budi.
        $dompet = $this->makeItem(
            reporter: $u['budi'],
            type: 'found',
            name: 'Dompet kulit hitam',
            description: 'Ditemukan di meja baca lantai 2 dekat jendela. Dompet kulit warna hitam, kondisi masih baik.',
            category: 'Dompet',
            location: 'Perpustakaan',
            daysAgo: 2,
            time: '10:15',
            status: 'in_verification',
        );
        $this->makeClaim(
            item: $dompet,
            claimant: $u['sari'],
            proof: 'Di dalam dompet ada KTM atas nama Sari Wulandari dan kartu ATM berwarna biru.',
        );
        $this->makeClaim(
            item: $dompet,
            claimant: $u['rina'],
            proof: 'Dompet pemberian ayah. Di bagian dalam ada foto keluarga dan beberapa struk fotokopi.',
            hoursAfter: 9,
        );

        $this->makeItem(
            reporter: $u['sari'],
            type: 'found',
            name: 'Kunci motor Honda',
            description: 'Kunci motor dengan gantungan karakter kecil, tergeletak di dekat pos satpam parkiran.',
            category: 'Kunci',
            location: 'Parkiran',
            daysAgo: 1,
            time: '16:40',
        );

        // Sudah selesai: satu klaim disetujui, satu ditolak otomatis.
        $flashdisk = $this->makeItem(
            reporter: $u['dimas'],
            type: 'found',
            name: 'Flashdisk Sandisk 32GB',
            description: 'Tertinggal di komputer nomor 7 setelah praktikum selesai.',
            category: 'Elektronik',
            location: 'Lab Komputer',
            daysAgo: 6,
            time: '13:20',
            status: 'completed',
        );
        $this->makeClaim(
            item: $flashdisk,
            claimant: $u['rina'],
            proof: 'Berisi folder TugasPAM dan beberapa file laporan berformat docx dengan nama depan Rina.',
            status: 'approved',
            verifier: $u['dimas'],
            note: 'Isi folder dan nama file sesuai penjelasan.',
            hoursAfter: 4,
        );
        $this->makeClaim(
            item: $flashdisk,
            claimant: $u['budi'],
            proof: 'Flashdisk saya berisi kumpulan materi kuliah semester lalu.',
            status: 'rejected',
            verifier: $u['dimas'],
            note: 'Barang sudah diserahkan kepada pemilik lain',
            hoursAfter: 8,
        );

        // Klaim pernah ditolak, tidak ada klaim lain, sehingga laporan kembali terbuka.
        $tas = $this->makeItem(
            reporter: $u['rina'],
            type: 'found',
            name: 'Tas ransel biru navy',
            description: 'Ditemukan di bangku kantin dekat kasir, dalam keadaan tertutup.',
            category: 'Tas',
            location: 'Kantin',
            daysAgo: 3,
            time: '12:05',
        );
        $this->makeClaim(
            item: $tas,
            claimant: $u['dimas'],
            proof: 'Tas ransel biru dengan banyak kantong di bagian depan.',
            status: 'rejected',
            verifier: $u['rina'],
            note: 'Ciri yang disebutkan tidak sesuai dengan barang yang ditemukan.',
            hoursAfter: 6,
        );

        $this->makeItem(
            reporter: $u['budi'],
            type: 'found',
            name: 'Kartu mahasiswa KTM',
            description: 'Ditemukan di lorong depan ruang kuliah. Nama pemilik tidak ditulis di sini, sebutkan nama dan NIM saat mengajukan klaim.',
            category: 'Dokumen',
            location: 'Gedung Kuliah',
            daysAgo: 1,
            time: '08:30',
        );

        $this->makeItem(
            reporter: $u['sari'],
            type: 'found',
            name: 'Jaket hoodie abu-abu',
            description: 'Tertinggal di serambi masjid setelah salat Asar.',
            category: 'Pakaian',
            location: 'Masjid',
            daysAgo: 4,
            time: '16:10',
        );

        // Satu klaim menunggu dari Budi: tampil di tab "Klaim Saya" milik Budi.
        $earphone = $this->makeItem(
            reporter: $u['dimas'],
            type: 'found',
            name: 'Earphone TWS putih',
            description: 'Ditemukan di rak buku bagian referensi, lengkap dengan case pengisi daya.',
            category: 'Elektronik',
            location: 'Perpustakaan',
            daysAgo: 1,
            time: '14:50',
            status: 'in_verification',
        );
        $this->makeClaim(
            item: $earphone,
            claimant: $u['budi'],
            proof: 'Earphone merek lokal dengan case putih. Ada goresan kecil di tutup case dan stiker huruf B.',
            hoursAfter: 3,
        );

        // ---- Laporan kehilangan ----------------------------------------------

        $this->makeItem(
            reporter: $u['rina'],
            type: 'lost',
            name: 'HP Samsung A14 hitam',
            description: 'Hilang setelah makan siang. Memakai casing bening dengan stiker bunga di bagian belakang.',
            category: 'HP',
            location: 'Kantin',
            daysAgo: 2,
            time: '12:30',
        );

        $this->makeItem(
            reporter: $u['dimas'],
            type: 'lost',
            name: 'Dompet coklat tua',
            description: 'Tertinggal di rak sepatu setelah salat Zuhur. Ukuran kecil, bahan kulit sintetis.',
            category: 'Dompet',
            location: 'Masjid',
            daysAgo: 5,
            time: '12:15',
        );

        $this->makeItem(
            reporter: $u['sari'],
            type: 'lost',
            name: 'Charger laptop Asus',
            description: 'Charger 65W dengan kabel yang dililit selotip hitam di dekat colokan.',
            category: 'Elektronik',
            location: 'Lab Komputer',
            daysAgo: 3,
            time: '15:00',
        );

        $this->makeItem(
            reporter: $u['budi'],
            type: 'lost',
            name: 'Botol minum hijau',
            description: 'Botol minum plastik warna hijau ukuran 750 ml, tertinggal di meja kuliah baris belakang.',
            category: 'Lainnya',
            location: 'Gedung Kuliah',
            daysAgo: 2,
            time: '09:45',
        );

        $this->makeItem(
            reporter: $u['rina'],
            type: 'lost',
            name: 'Kacamata bingkai hitam',
            description: 'Kacamata minus dengan bingkai hitam tebal, kemungkinan tertinggal di area diskusi.',
            category: 'Lainnya',
            location: 'Perpustakaan',
            daysAgo: 7,
            time: '11:00',
        );
    }

    private function makeItem(
        User $reporter,
        string $type,
        string $name,
        string $description,
        string $category,
        string $location,
        int $daysAgo,
        string $time,
        string $status = 'open',
    ): Item {
        [$hour, $minute] = array_map('intval', explode(':', $time));
        $happenedAt = now()->subDays($daysAgo)->setTime($hour, $minute);
        $reportedAt = $happenedAt->copy()->addHour();

        return Item::firstOrCreate(
            ['user_id' => $reporter->id, 'name' => $name],
            [
                'category_id' => ItemCategory::firstOrCreate(['name' => $category])->id,
                'location_id' => Location::firstOrCreate(['name' => $location])->id,
                'type'        => $type,
                'description' => $description,
                'photo'       => $this->copyDemoPhoto($name),
                'event_date'  => $happenedAt->toDateString(),
                'event_time'  => $happenedAt->format('H:i:s'),
                'status'      => $status,
                'created_at'  => $reportedAt,
                'updated_at'  => $reportedAt,
            ]
        );
    }

    private function makeClaim(
        Item $item,
        User $claimant,
        string $proof,
        string $status = 'pending',
        ?User $verifier = null,
        ?string $note = null,
        int $hoursAfter = 5,
    ): Claim {
        $submittedAt = $item->created_at->copy()->addHours($hoursAfter);
        $verifiedAt = $verifier ? $submittedAt->copy()->addHours(3) : null;

        return Claim::firstOrCreate(
            ['item_id' => $item->id, 'claimant_id' => $claimant->id],
            [
                'proof_description' => $proof,
                'status'            => $status,
                'verified_by'       => $verifier?->id,
                'verifier_note'     => $note,
                'verified_at'       => $verifiedAt,
                'created_at'        => $submittedAt,
                'updated_at'        => $verifiedAt ?? $submittedAt,
            ]
        );
    }

    /** Menyalin foto contoh (jika ada) ke penyimpanan publik dan mengembalikan path-nya. */
    private function copyDemoPhoto(string $name): ?string
    {
        $file = 'demo-'.\Illuminate\Support\Str::slug($name).'.jpg';
        $source = database_path('seeders/demo-photos/'.$file);

        if (! File::exists($source)) {
            return null;
        }

        Storage::disk('public')->put('items/'.$file, File::get($source));

        return 'items/'.$file;
    }
}
