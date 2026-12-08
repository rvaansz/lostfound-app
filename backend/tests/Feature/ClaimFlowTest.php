<?php

namespace Tests\Feature;

use App\Models\Claim;
use App\Models\Item;
use App\Models\ItemCategory;
use App\Models\Location;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ClaimFlowTest extends TestCase
{
    use RefreshDatabase;

    private const PROOF = 'Di dalam dompet ada KTM atas nama saya dan foto keluarga';

    private function makeItem(User $reporter, string $type = 'found', string $status = 'open'): Item
    {
        return Item::create([
            'user_id'     => $reporter->id,
            'category_id' => ItemCategory::firstOrCreate(['name' => 'Dompet'])->id,
            'location_id' => Location::firstOrCreate(['name' => 'Perpustakaan'])->id,
            'type'        => $type,
            'name'        => 'Dompet hitam',
            'description' => 'Ditemukan di meja baca',
            'event_date'  => now()->toDateString(),
            'status'      => $status,
        ]);
    }

    private function makeClaim(Item $item, User $claimant): Claim
    {
        return Claim::create([
            'item_id'           => $item->id,
            'claimant_id'       => $claimant->id,
            'proof_description' => self::PROOF,
            'status'            => 'pending',
        ]);
    }

    // --- Mengajukan klaim -------------------------------------------------

    public function test_pengguna_lain_dapat_mengajukan_klaim_dan_status_laporan_berubah(): void
    {
        $finder = User::factory()->create();
        $owner = User::factory()->create();
        $item = $this->makeItem($finder);
        Sanctum::actingAs($owner);

        $this->postJson("/api/items/{$item->id}/claims", ['proof_description' => self::PROOF])
            ->assertCreated()
            ->assertJsonPath('data.status', 'pending');

        $this->assertSame('in_verification', $item->fresh()->status);
        $this->assertDatabaseHas('claims', ['item_id' => $item->id, 'claimant_id' => $owner->id]);
    }

    public function test_pelapor_tidak_bisa_mengklaim_laporannya_sendiri(): void
    {
        $finder = User::factory()->create();
        $item = $this->makeItem($finder);
        Sanctum::actingAs($finder);

        $this->postJson("/api/items/{$item->id}/claims", ['proof_description' => self::PROOF])
            ->assertStatus(422);

        $this->assertDatabaseCount('claims', 0);
    }

    public function test_klaim_hanya_bisa_diajukan_pada_laporan_penemuan(): void
    {
        $reporter = User::factory()->create();
        $item = $this->makeItem($reporter, type: 'lost');
        Sanctum::actingAs(User::factory()->create());

        $this->postJson("/api/items/{$item->id}/claims", ['proof_description' => self::PROOF])
            ->assertStatus(422);
    }

    public function test_laporan_yang_sudah_selesai_tidak_bisa_diklaim(): void
    {
        $finder = User::factory()->create();
        $item = $this->makeItem($finder, status: 'completed');
        Sanctum::actingAs(User::factory()->create());

        $this->postJson("/api/items/{$item->id}/claims", ['proof_description' => self::PROOF])
            ->assertStatus(422);
    }

    public function test_pengguna_tidak_bisa_mengklaim_barang_yang_sama_dua_kali(): void
    {
        $finder = User::factory()->create();
        $owner = User::factory()->create();
        $item = $this->makeItem($finder);
        Sanctum::actingAs($owner);

        $this->postJson("/api/items/{$item->id}/claims", ['proof_description' => self::PROOF])
            ->assertCreated();
        $this->postJson("/api/items/{$item->id}/claims", ['proof_description' => self::PROOF])
            ->assertStatus(422);

        $this->assertDatabaseCount('claims', 1);
    }

    public function test_bukti_kepemilikan_wajib_diisi_minimal_10_karakter(): void
    {
        $finder = User::factory()->create();
        $item = $this->makeItem($finder);
        Sanctum::actingAs(User::factory()->create());

        $this->postJson("/api/items/{$item->id}/claims", ['proof_description' => 'pendek'])
            ->assertStatus(422)
            ->assertJsonValidationErrors('proof_description');
    }

    // --- Memeriksa klaim --------------------------------------------------

    public function test_menyetujui_klaim_menyelesaikan_laporan_dan_menolak_klaim_lain(): void
    {
        $finder = User::factory()->create();
        $claimantA = User::factory()->create(['phone' => '0811111111']);
        $claimantB = User::factory()->create();
        $item = $this->makeItem($finder, status: 'in_verification');
        $claimA = $this->makeClaim($item, $claimantA);
        $claimB = $this->makeClaim($item, $claimantB);
        Sanctum::actingAs($finder);

        $this->postJson("/api/claims/{$claimA->id}/approve")
            ->assertOk()
            ->assertJsonPath('data.status', 'approved')
            ->assertJsonPath('data.contact.name', $claimantA->name)
            ->assertJsonPath('data.contact.phone', '0811111111');

        $this->assertSame('rejected', $claimB->fresh()->status);
        $this->assertSame('completed', $item->fresh()->status);
    }

    public function test_menolak_klaim_wajib_disertai_alasan(): void
    {
        $finder = User::factory()->create();
        $item = $this->makeItem($finder, status: 'in_verification');
        $claim = $this->makeClaim($item, User::factory()->create());
        Sanctum::actingAs($finder);

        $this->postJson("/api/claims/{$claim->id}/reject")
            ->assertStatus(422)
            ->assertJsonValidationErrors('verifier_note');

        $this->assertSame('pending', $claim->fresh()->status);
    }

    public function test_menolak_satu_satunya_klaim_mengembalikan_laporan_ke_open(): void
    {
        $finder = User::factory()->create();
        $item = $this->makeItem($finder, status: 'in_verification');
        $claim = $this->makeClaim($item, User::factory()->create());
        Sanctum::actingAs($finder);

        $this->postJson("/api/claims/{$claim->id}/reject", ['verifier_note' => 'Ciri tidak sesuai'])
            ->assertOk()
            ->assertJsonPath('data.status', 'rejected')
            ->assertJsonPath('data.verifier_note', 'Ciri tidak sesuai');

        $this->assertSame('open', $item->fresh()->status);
    }

    public function test_menolak_satu_klaim_tidak_membuka_laporan_jika_masih_ada_klaim_lain(): void
    {
        $finder = User::factory()->create();
        $item = $this->makeItem($finder, status: 'in_verification');
        $claimA = $this->makeClaim($item, User::factory()->create());
        $this->makeClaim($item, User::factory()->create());
        Sanctum::actingAs($finder);

        $this->postJson("/api/claims/{$claimA->id}/reject", ['verifier_note' => 'Tidak cocok'])
            ->assertOk();

        $this->assertSame('in_verification', $item->fresh()->status);
    }

    public function test_klaim_yang_sudah_diproses_tidak_bisa_diproses_lagi(): void
    {
        $finder = User::factory()->create();
        $item = $this->makeItem($finder, status: 'in_verification');
        $claim = $this->makeClaim($item, User::factory()->create());
        Sanctum::actingAs($finder);

        $this->postJson("/api/claims/{$claim->id}/approve")->assertOk();
        $this->postJson("/api/claims/{$claim->id}/approve")->assertStatus(422);
    }

    // --- Hak akses --------------------------------------------------------

    public function test_orang_lain_tidak_bisa_memverifikasi_klaim(): void
    {
        $finder = User::factory()->create();
        $item = $this->makeItem($finder, status: 'in_verification');
        $claim = $this->makeClaim($item, User::factory()->create());
        Sanctum::actingAs(User::factory()->create());

        $this->postJson("/api/claims/{$claim->id}/approve")->assertForbidden();

        $this->assertSame('pending', $claim->fresh()->status);
    }

    public function test_admin_bisa_memverifikasi_klaim_milik_orang_lain(): void
    {
        $finder = User::factory()->create();
        $item = $this->makeItem($finder, status: 'in_verification');
        $claim = $this->makeClaim($item, User::factory()->create());
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        $this->postJson("/api/claims/{$claim->id}/approve")
            ->assertOk()
            ->assertJsonPath('data.status', 'approved');
    }

    public function test_admin_tidak_bisa_memverifikasi_klaim_miliknya_sendiri(): void
    {
        $finder = User::factory()->create();
        $admin = User::factory()->create(['role' => 'admin']);
        $item = $this->makeItem($finder, status: 'in_verification');
        $claim = $this->makeClaim($item, $admin);
        Sanctum::actingAs($admin);

        $this->postJson("/api/claims/{$claim->id}/approve")->assertForbidden();
    }

    public function test_daftar_klaim_pada_laporan_hanya_untuk_pemilik_atau_admin(): void
    {
        $finder = User::factory()->create();
        $claimant = User::factory()->create();
        $item = $this->makeItem($finder, status: 'in_verification');
        $this->makeClaim($item, $claimant);

        Sanctum::actingAs($claimant);
        $this->getJson("/api/items/{$item->id}/claims")->assertForbidden();

        Sanctum::actingAs($finder);
        $this->getJson("/api/items/{$item->id}/claims")
            ->assertOk()
            ->assertJsonCount(1, 'data');
    }

    public function test_detail_klaim_hanya_untuk_pihak_yang_terlibat(): void
    {
        $finder = User::factory()->create();
        $claimant = User::factory()->create();
        $item = $this->makeItem($finder, status: 'in_verification');
        $claim = $this->makeClaim($item, $claimant);

        Sanctum::actingAs(User::factory()->create());
        $this->getJson("/api/claims/{$claim->id}")->assertForbidden();

        Sanctum::actingAs($claimant);
        $this->getJson("/api/claims/{$claim->id}")->assertOk();
    }

    // --- Kontak dan riwayat -------------------------------------------------

    public function test_kontak_tidak_muncul_sebelum_klaim_disetujui(): void
    {
        $finder = User::factory()->create();
        $claimant = User::factory()->create();
        $item = $this->makeItem($finder, status: 'in_verification');
        $claim = $this->makeClaim($item, $claimant);
        Sanctum::actingAs($claimant);

        $this->getJson("/api/claims/{$claim->id}")
            ->assertOk()
            ->assertJsonMissingPath('data.contact');
    }

    public function test_pengaju_melihat_kontak_penemu_setelah_klaim_disetujui(): void
    {
        $finder = User::factory()->create(['phone' => '0822222222']);
        $claimant = User::factory()->create();
        $item = $this->makeItem($finder, status: 'in_verification');
        $claim = $this->makeClaim($item, $claimant);

        Sanctum::actingAs($finder);
        $this->postJson("/api/claims/{$claim->id}/approve")->assertOk();

        Sanctum::actingAs($claimant);
        $this->getJson("/api/claims/{$claim->id}")
            ->assertOk()
            ->assertJsonPath('data.contact.name', $finder->name)
            ->assertJsonPath('data.contact.phone', '0822222222');
    }

    public function test_riwayat_klaim_hanya_memuat_klaim_milik_sendiri(): void
    {
        $finder = User::factory()->create();
        $me = User::factory()->create();
        $other = User::factory()->create();
        $itemA = $this->makeItem($finder);
        $itemB = $this->makeItem($finder);
        $this->makeClaim($itemA, $me);
        $this->makeClaim($itemB, $other);
        Sanctum::actingAs($me);

        $this->getJson('/api/my/claims')
            ->assertOk()
            ->assertJsonCount(1, 'data');
    }
}
