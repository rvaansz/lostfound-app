<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AuthApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_register_mengembalikan_token_dan_data_pengguna(): void
    {
        $this->postJson('/api/register', [
            'name'     => 'Budi',
            'email'    => 'budi@mail.com',
            'phone'    => '081234567890',
            'password' => 'rahasia123',
        ])
            ->assertCreated()
            ->assertJsonStructure(['message', 'user' => ['id', 'name', 'email'], 'token'])
            ->assertJsonPath('user.role', 'user');

        $this->assertDatabaseHas('users', ['email' => 'budi@mail.com']);
    }

    public function test_register_tidak_bisa_menentukan_role_sendiri(): void
    {
        $this->postJson('/api/register', [
            'name'     => 'Budi',
            'email'    => 'budi@mail.com',
            'password' => 'rahasia123',
            'role'     => 'admin',
        ])
            ->assertCreated()
            ->assertJsonPath('user.role', 'user');
    }

    public function test_register_menolak_email_yang_sudah_dipakai_dan_password_pendek(): void
    {
        User::factory()->create(['email' => 'budi@mail.com']);

        $this->postJson('/api/register', [
            'name'     => 'Budi',
            'email'    => 'budi@mail.com',
            'password' => 'pendek',
        ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['email', 'password']);
    }

    public function test_login_dengan_password_salah_ditolak(): void
    {
        User::factory()->create(['email' => 'budi@mail.com']);

        $this->postJson('/api/login', [
            'email'    => 'budi@mail.com',
            'password' => 'salah-total',
        ])->assertStatus(401);
    }

    public function test_login_yang_benar_mengembalikan_token(): void
    {
        // Password bawaan UserFactory adalah "password".
        User::factory()->create(['email' => 'budi@mail.com']);

        $this->postJson('/api/login', [
            'email'    => 'budi@mail.com',
            'password' => 'password',
        ])
            ->assertOk()
            ->assertJsonStructure(['message', 'user', 'token']);
    }

    public function test_endpoint_yang_dilindungi_menolak_request_tanpa_token(): void
    {
        $this->getJson('/api/items')->assertUnauthorized();
        $this->getJson('/api/me')->assertUnauthorized();
    }

    public function test_me_mengembalikan_pengguna_yang_sedang_login(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->getJson('/api/me')
            ->assertOk()
            ->assertJsonPath('user.id', $user->id);
    }

    public function test_logout_mencabut_token_yang_dipakai(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('mobile')->plainTextToken;

        $this->withToken($token)->postJson('/api/logout')->assertOk();

        $this->assertDatabaseCount('personal_access_tokens', 0);
    }
}
