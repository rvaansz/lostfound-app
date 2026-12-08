<?php

namespace Tests\Feature;

use App\Models\Item;
use App\Models\ItemCategory;
use App\Models\Location;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ItemApiTest extends TestCase
{
    use RefreshDatabase;

    private function payload(array $overrides = []): array
    {
        return array_merge([
            'type'        => 'found',
            'name'        => 'Dompet hitam',
            'description' => 'Ditemukan di meja baca lantai 2',
            'category_id' => ItemCategory::firstOrCreate(['name' => 'Dompet'])->id,
            'location_id' => Location::firstOrCreate(['name' => 'Perpustakaan'])->id,
            'event_date'  => now()->toDateString(),
        ], $overrides);
    }

    private function makeItem(User $reporter, array $overrides = []): Item
    {
        return Item::create(array_merge([
            'user_id'     => $reporter->id,
            'category_id' => ItemCategory::firstOrCreate(['name' => 'Dompet'])->id,
            'location_id' => Location::firstOrCreate(['name' => 'Perpustakaan'])->id,
            'type'        => 'found',
            'name'        => 'Dompet hitam',
            'description' => 'Ditemukan di meja baca',
            'event_date'  => now()->toDateString(),
            'status'      => 'open',
        ], $overrides));
    }

    public function test_membuat_laporan_dengan_foto_menyimpan_file_dan_berstatus_open(): void
    {
        Storage::fake('public');
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson('/api/items', $this->payload([
            'photo' => UploadedFile::fake()->create('dompet.jpg', 100, 'image/jpeg'),
        ]));

        $response->assertCreated()
            ->assertJsonPath('data.status', 'open')
            ->assertJsonPath('data.type', 'found');

        $this->assertCount(1, Storage::disk('public')->allFiles('items'));
        $this->assertDatabaseCount('items', 1);
    }

    public function test_pelapor_diambil_dari_token_bukan_dari_input(): void
    {
        $user = User::factory()->create();
        $other = User::factory()->create();
        Sanctum::actingAs($user);

        $this->postJson('/api/items', $this->payload(['user_id' => $other->id]))
            ->assertCreated();

        $this->assertDatabaseHas('items', ['user_id' => $user->id]);
    }

    public function test_laporan_menolak_data_yang_tidak_valid(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/items', [])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['type', 'name', 'description', 'category_id', 'location_id', 'event_date']);
    }

    public function test_tanggal_kejadian_tidak_boleh_di_masa_depan(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/items', $this->payload(['event_date' => now()->addDay()->toDateString()]))
            ->assertStatus(422)
            ->assertJsonValidationErrors('event_date');
    }

    public function test_filter_status_active_menyembunyikan_laporan_selesai(): void
    {
        $user = User::factory()->create();
        $this->makeItem($user, ['status' => 'open']);
        $this->makeItem($user, ['status' => 'in_verification']);
        $this->makeItem($user, ['status' => 'completed']);
        Sanctum::actingAs($user);

        $this->getJson('/api/items?status=active')
            ->assertOk()
            ->assertJsonCount(2, 'data');

        $this->getJson('/api/items')
            ->assertOk()
            ->assertJsonCount(3, 'data');
    }

    public function test_pencarian_dan_filter_jenis_laporan(): void
    {
        $user = User::factory()->create();
        $this->makeItem($user, ['name' => 'Dompet hitam', 'type' => 'found']);
        $this->makeItem($user, ['name' => 'Kunci motor', 'type' => 'lost']);
        Sanctum::actingAs($user);

        $this->getJson('/api/items?search=kunci')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'Kunci motor');

        $this->getJson('/api/items?type=found')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.type', 'found');
    }

    public function test_pengguna_lain_tidak_bisa_menghapus_laporan(): void
    {
        $owner = User::factory()->create();
        $item = $this->makeItem($owner);
        Sanctum::actingAs(User::factory()->create());

        $this->deleteJson("/api/items/{$item->id}")->assertForbidden();

        $this->assertDatabaseHas('items', ['id' => $item->id]);
    }

    public function test_pemilik_bisa_menghapus_laporan_yang_masih_open(): void
    {
        $owner = User::factory()->create();
        $item = $this->makeItem($owner);
        Sanctum::actingAs($owner);

        $this->deleteJson("/api/items/{$item->id}")->assertOk();

        $this->assertDatabaseMissing('items', ['id' => $item->id]);
    }

    public function test_laporan_yang_sudah_diproses_tidak_bisa_diubah(): void
    {
        $owner = User::factory()->create();
        $item = $this->makeItem($owner, ['status' => 'in_verification']);
        Sanctum::actingAs($owner);

        $this->postJson("/api/items/{$item->id}", ['name' => 'Nama baru'])
            ->assertStatus(422);

        $this->assertSame('Dompet hitam', $item->fresh()->name);
    }

    public function test_riwayat_hanya_memuat_laporan_milik_sendiri(): void
    {
        $me = User::factory()->create();
        $other = User::factory()->create();
        $this->makeItem($me);
        $this->makeItem($other);
        Sanctum::actingAs($me);

        $this->getJson('/api/my/items')
            ->assertOk()
            ->assertJsonCount(1, 'data');
    }
}
