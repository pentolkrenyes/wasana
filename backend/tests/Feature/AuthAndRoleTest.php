<?php

namespace Tests\Feature;

use App\Enums\UserRole;
use App\Http\Middleware\EnsureUserHasRole;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AuthAndRoleTest extends TestCase
{
    use RefreshDatabase;

    public function test_customer_registration_succeeds_and_normalizes_phone(): void
    {
        $response = $this->postJson('/api/v1/register', [
            'name' => 'Aulia Putri',
            'phone' => '0812-3456-7890',
            'email' => 'Aulia@Example.com',
            'password' => 'SecretPass123',
            'password_confirmation' => 'SecretPass123',
        ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Registrasi berhasil',
                'data' => [
                    'token_type' => 'Bearer',
                    'user' => [
                        'name' => 'Aulia Putri',
                        'phone' => '6281234567890',
                        'email' => 'aulia@example.com',
                        'role' => 'customer',
                    ],
                ],
            ])
            ->assertJsonStructure([
                'success',
                'message',
                'data' => [
                    'user' => ['id', 'name', 'phone', 'email', 'role', 'role_label', 'created_at', 'updated_at'],
                    'token',
                    'token_type',
                    'expires_at',
                ],
                'meta',
            ])
            ->assertJsonMissingPath('data.user.password')
            ->assertJsonMissingPath('data.user.remember_token');

        $user = User::where('phone', '6281234567890')->firstOrFail();
        $this->assertSame(UserRole::Customer, $user->role);
        $this->assertTrue(Hash::check('SecretPass123', $user->password));
        $this->assertNotSame('SecretPass123', $user->password);
        $this->assertCount(1, $user->tokens);
    }

    public function test_registration_rejects_duplicate_phone_across_formats(): void
    {
        User::factory()->create([
            'phone' => '6281234567890',
        ]);

        $response = $this->postJson('/api/v1/register', [
            'name' => 'Bima',
            'phone' => '+62 812 3456 7890',
            'email' => 'bima@example.com',
            'password' => 'SecretPass123',
            'password_confirmation' => 'SecretPass123',
        ]);

        $response->assertStatus(422)
            ->assertJson([
                'success' => false,
                'message' => 'Data yang dikirim belum valid',
            ])
            ->assertJsonValidationErrors(['phone']);
    }

    public function test_registration_rejects_duplicate_email(): void
    {
        User::factory()->create([
            'email' => 'dup@example.com',
        ]);

        $response = $this->postJson('/api/v1/register', [
            'name' => 'Citra',
            'phone' => '081299988877',
            'email' => 'DUP@example.com',
            'password' => 'SecretPass123',
            'password_confirmation' => 'SecretPass123',
        ]);

        $response->assertStatus(422)
            ->assertJson([
                'success' => false,
            ])
            ->assertJsonValidationErrors(['email']);
    }

    public function test_registration_cannot_create_admin_and_rejects_role_input(): void
    {
        $response = $this->postJson('/api/v1/register', [
            'name' => 'Attacker',
            'phone' => '081200001111',
            'email' => 'attacker@example.com',
            'password' => 'SecretPass123',
            'password_confirmation' => 'SecretPass123',
            'role' => 'admin',
        ]);

        $response->assertStatus(422)
            ->assertJson([
                'success' => false,
            ])
            ->assertJsonValidationErrors(['role']);

        $this->assertDatabaseMissing('users', ['phone' => '6281200001111']);
        $this->assertSame(0, User::where('role', UserRole::Admin)->count());
    }

    public function test_customer_and_admin_can_login_with_phone_number(): void
    {
        User::factory()->create([
            'phone' => '6281311112222',
            'password' => 'CustomerPass123',
        ]);

        User::factory()->admin()->create([
            'phone' => '6285869757356',
            'password' => 'AdminPass123',
        ]);

        $customerResponse = $this->postJson('/api/v1/login', [
            'identifier' => '0813-1111-2222',
            'password' => 'CustomerPass123',
        ]);

        $customerResponse->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Login berhasil',
                'data' => [
                    'token_type' => 'Bearer',
                    'user' => [
                        'phone' => '6281311112222',
                        'role' => 'customer',
                    ],
                ],
            ])
            ->assertJsonStructure([
                'data' => ['user', 'token', 'token_type', 'expires_at'],
            ]);

        $adminResponse = $this->postJson('/api/v1/login', [
            'identifier' => '6285869757356',
            'password' => 'AdminPass123',
        ]);

        $adminResponse->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'user' => [
                        'phone' => '6285869757356',
                        'role' => 'admin',
                    ],
                ],
            ]);
    }

    public function test_user_can_login_with_email(): void
    {
        User::factory()->create([
            'email' => 'calon@wasana.test',
            'password' => 'EmailPass123',
        ]);

        $response = $this->postJson('/api/v1/login', [
            'identifier' => 'Calon@Wasana.test',
            'password' => 'EmailPass123',
        ]);

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Login berhasil',
                'data' => [
                    'user' => [
                        'email' => 'calon@wasana.test',
                        'role' => 'customer',
                    ],
                ],
            ]);
    }

    public function test_login_with_wrong_password_or_unknown_identifier_returns_generic_error(): void
    {
        User::factory()->create([
            'phone' => '6281399990000',
            'email' => 'user@wasana.test',
            'password' => 'RightPass123',
        ]);

        $wrongPasswordResponse = $this->postJson('/api/v1/login', [
            'identifier' => 'user@wasana.test',
            'password' => 'WrongPass123',
        ]);

        $unknownUserResponse = $this->postJson('/api/v1/login', [
            'identifier' => 'tidakada@wasana.test',
            'password' => 'WrongPass123',
        ]);

        $expectedPayload = [
            'success' => false,
            'message' => 'Email/WhatsApp atau password tidak valid',
        ];

        $wrongPasswordResponse->assertStatus(401)->assertJson($expectedPayload);
        $unknownUserResponse->assertStatus(401)->assertJson($expectedPayload);
    }

    public function test_logout_revokes_current_sanctum_token(): void
    {
        $user = User::factory()->create([
            'phone' => '6281212121212',
            'password' => 'LogoutPass123',
        ]);

        $login = $this->postJson('/api/v1/login', [
            'identifier' => '6281212121212',
            'password' => 'LogoutPass123',
        ])->assertStatus(200);

        $token = $login->json('data.token');
        $this->assertNotEmpty($token);

        $this->withToken($token)
            ->postJson('/api/v1/logout')
            ->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Logout berhasil',
            ]);

        $this->assertSame(0, $user->fresh()->tokens()->count());

        $this->app['auth']->forgetGuards();

        $this->withToken($token)
            ->getJson('/api/v1/profile')
            ->assertStatus(401);
    }

    public function test_protected_profile_and_auth_endpoints_require_authentication(): void
    {
        $this->getJson('/api/v1/profile')->assertStatus(401);
        $this->putJson('/api/v1/profile', [])->assertStatus(401);
        $this->postJson('/api/v1/change-password', [])->assertStatus(401);
        $this->putJson('/api/v1/profile/password', [])->assertStatus(401);
        $this->postJson('/api/v1/logout')->assertStatus(401);
        $this->getJson('/api/v1/admin/auth-check')->assertStatus(401);
    }

    public function test_authenticated_customer_can_view_and_update_own_profile(): void
    {
        $otherUser = User::factory()->create([
            'phone' => '6281111111111',
            'email' => 'other@wasana.test',
        ]);

        $customer = User::factory()->create([
            'name' => 'Nama Awal',
            'phone' => '6281222222222',
            'email' => 'awal@wasana.test',
        ]);

        $token = $customer->createToken('test-device')->plainTextToken;

        $this->withToken($token)
            ->getJson('/api/v1/profile')
            ->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'user' => [
                        'id' => $customer->id,
                        'name' => 'Nama Awal',
                        'phone' => '6281222222222',
                        'email' => 'awal@wasana.test',
                        'role' => 'customer',
                    ],
                ],
            ])
            ->assertJsonMissingPath('data.user.password');

        // Reject phone already used by another account.
        $this->withToken($token)
            ->putJson('/api/v1/profile', [
                'name' => 'Nama Baru',
                'phone' => $otherUser->phone,
                'email' => 'baru@wasana.test',
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['phone']);

        // Allow updating own profile with normalized phone.
        $this->withToken($token)
            ->putJson('/api/v1/profile', [
                'name' => 'Nama Baru',
                'phone' => '0812-3333-4444',
                'email' => 'Baru@Wasana.test',
            ])
            ->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Profil berhasil diperbarui',
                'data' => [
                    'user' => [
                        'name' => 'Nama Baru',
                        'phone' => '6281233334444',
                        'email' => 'baru@wasana.test',
                        'role' => 'customer',
                    ],
                ],
            ]);
    }

    public function test_customer_cannot_access_admin_endpoint(): void
    {
        $customer = User::factory()->create();
        $token = $customer->createToken('customer-device')->plainTextToken;

        $this->withToken($token)
            ->getJson('/api/v1/admin/auth-check')
            ->assertStatus(403)
            ->assertJson([
                'success' => false,
                'message' => 'Anda tidak memiliki izin untuk mengakses resource ini',
            ]);
    }

    public function test_admin_can_access_admin_endpoint_and_role_middleware_enforces_customer_guard(): void
    {
        $admin = User::factory()->admin()->create();
        $customer = User::factory()->create();
        $adminToken = $admin->createToken('admin-device')->plainTextToken;

        $this->withToken($adminToken)
            ->getJson('/api/v1/admin/auth-check')
            ->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'user' => [
                        'id' => $admin->id,
                        'role' => 'admin',
                    ],
                ],
            ]);

        // Verify role:customer middleware rejects admin and permits customer.
        $middleware = new EnsureUserHasRole;

        $adminRequest = Request::create('/api/v1/test-customer', 'GET');
        $adminRequest->setUserResolver(fn () => $admin);
        $adminCheck = $middleware->handle($adminRequest, fn () => response()->json(['ok' => true]), 'customer');
        $this->assertSame(403, $adminCheck->getStatusCode());

        $customerRequest = Request::create('/api/v1/test-customer', 'GET');
        $customerRequest->setUserResolver(fn () => $customer);
        $customerCheck = $middleware->handle($customerRequest, fn () => response()->json(['ok' => true]), 'customer');
        $this->assertSame(200, $customerCheck->getStatusCode());
    }

    public function test_customer_cannot_change_role_via_profile_endpoint(): void
    {
        $customer = User::factory()->create([
            'name' => 'Customer Tetap',
            'phone' => '6281277778888',
            'email' => 'tetap@wasana.test',
        ]);
        $token = $customer->createToken('customer-device')->plainTextToken;

        $this->withToken($token)
            ->putJson('/api/v1/profile', [
                'name' => 'Customer Tetap',
                'phone' => '6281277778888',
                'email' => 'tetap@wasana.test',
                'role' => 'admin',
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['role']);

        $this->assertSame(UserRole::Customer, $customer->fresh()->role);
    }

    public function test_change_password_succeeds_and_revokes_other_tokens(): void
    {
        $user = User::factory()->create([
            'phone' => '6281255556666',
            'password' => 'OldPass123',
        ]);

        $otherToken = $user->createToken('old-device')->plainTextToken;
        $currentToken = $user->createToken('current-device')->plainTextToken;

        $this->withToken($currentToken)
            ->postJson('/api/v1/change-password', [
                'current_password' => 'OldPass123',
                'password' => 'NewPass456',
                'password_confirmation' => 'NewPass456',
            ])
            ->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Password berhasil diperbarui',
            ]);

        $user->refresh();
        $this->assertTrue(Hash::check('NewPass456', $user->password));
        $this->assertFalse(Hash::check('OldPass123', $user->password));

        // Current token stays valid; other token is revoked.
        $this->app['auth']->forgetGuards();
        $this->withToken($currentToken)->getJson('/api/v1/profile')->assertStatus(200);

        $this->app['auth']->forgetGuards();
        $this->withToken($otherToken)->getJson('/api/v1/profile')->assertStatus(401);
    }

    public function test_change_password_rejects_wrong_current_password(): void
    {
        $user = User::factory()->create([
            'password' => 'OldPass123',
        ]);
        $token = $user->createToken('device')->plainTextToken;

        $this->withToken($token)
            ->postJson('/api/v1/change-password', [
                'current_password' => 'WrongOldPass123',
                'password' => 'NewPass456',
                'password_confirmation' => 'NewPass456',
            ])
            ->assertStatus(422)
            ->assertJson([
                'success' => false,
                'message' => 'Data yang dikirim belum valid',
            ])
            ->assertJsonValidationErrors(['current_password']);

        $this->assertTrue(Hash::check('OldPass123', $user->fresh()->password));
    }

    public function test_login_and_registration_rate_limiting_returns_429(): void
    {
        User::factory()->create([
            'phone' => '6281288889999',
            'password' => 'RightPass123',
        ]);

        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/v1/login', [
                'identifier' => '081288889999',
                'password' => 'WrongPass123',
            ])->assertStatus(401);
        }

        $this->postJson('/api/v1/login', [
            'identifier' => '+62812-8888-9999',
            'password' => 'WrongPass123',
        ])->assertStatus(429)
            ->assertJson([
                'success' => false,
            ]);

        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/v1/register', [
                'name' => 'Test',
                'phone' => 'invalid',
                'password' => 'short',
            ])->assertStatus(422);
        }

        $this->postJson('/api/v1/register', [
            'name' => 'Test',
            'phone' => '081234567899',
            'password' => 'SecretPass123',
            'password_confirmation' => 'SecretPass123',
        ])->assertStatus(429)
            ->assertJson([
                'success' => false,
            ]);
    }
}
