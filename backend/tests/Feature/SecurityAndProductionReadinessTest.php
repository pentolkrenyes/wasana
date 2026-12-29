<?php

namespace Tests\Feature;

use App\Enums\BookingStatus;
use App\Models\Booking;
use App\Models\Gallery;
use App\Models\Package;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Env;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Storage;
use RuntimeException;
use Tests\TestCase;

class SecurityAndProductionReadinessTest extends TestCase
{
    use RefreshDatabase;

    public function test_idor_and_customer_data_isolation_enforced_across_bookings_and_admin_endpoints(): void
    {
        $this->seed(DatabaseSeeder::class);

        $package = Package::where('slug', 'paket-aruna')->firstOrFail();
        $customerA = User::factory()->create(['phone' => '6281111111111', 'email' => 'customera@example.com']);
        $customerB = User::factory()->create(['phone' => '6282222222222', 'email' => 'customerb@example.com']);
        $tokenA = $customerA->createToken('customer-a')->plainTextToken;
        $tokenB = $customerB->createToken('customer-b')->plainTextToken;

        $bookingB = Booking::factory()->forPackage($package)->create([
            'user_id' => $customerB->id,
            'booking_code' => 'WSN-20261229-ISOL01',
            'internal_note' => 'Catatan internal rahasia milik admin',
            'status' => BookingStatus::Pending,
        ]);

        // Guest cannot access customer or admin private endpoints
        $this->getJson('/api/v1/my-bookings')->assertStatus(401);
        $this->getJson('/api/v1/my-bookings/'.$bookingB->id)->assertStatus(401);
        $this->getJson('/api/v1/admin/dashboard')->assertStatus(401);
        $this->getJson('/api/v1/admin/clients')->assertStatus(401);

        // Customer A cannot access Customer B's booking (404 to prevent existence enumeration)
        $this->asToken($tokenA)
            ->getJson('/api/v1/my-bookings/'.$bookingB->id)
            ->assertStatus(404);

        // Customer A booking list only contains own data and never leaks Customer B's booking
        $this->asToken($tokenA)
            ->getJson('/api/v1/my-bookings')
            ->assertStatus(200)
            ->assertJsonCount(0, 'data');

        // Customer B sees own booking without internal_note or password fields
        $this->asToken($tokenB)
            ->getJson('/api/v1/my-bookings/'.$bookingB->id)
            ->assertStatus(200)
            ->assertJsonMissingPath('data.internal_note')
            ->assertJsonMissingPath('data.idempotency_key')
            ->assertJsonMissingPath('data.idempotency_hash');

        // Customer A cannot access any admin endpoint
        $this->asToken($tokenA)->getJson('/api/v1/admin/dashboard')->assertStatus(403);
        $this->asToken($tokenA)->getJson('/api/v1/admin/bookings/'.$bookingB->id)->assertStatus(403);
        $this->asToken($tokenA)->patchJson('/api/v1/admin/bookings/'.$bookingB->id.'/status', ['status' => 'confirmed'])->assertStatus(403);
        $this->asToken($tokenA)->getJson('/api/v1/admin/packages')->assertStatus(403);
        $this->asToken($tokenA)->getJson('/api/v1/admin/clients/'.$customerB->id)->assertStatus(403);
    }

    public function test_login_and_register_rate_limiting_blocks_excessive_attempts(): void
    {
        User::factory()->create([
            'phone' => '6281234500001',
            'email' => 'ratelimit@example.com',
            'password' => 'StrongPass123',
        ]);

        for ($i = 1; $i <= 5; $i++) {
            $this->withServerVariables(['REMOTE_ADDR' => '203.0.113.77'])
                ->postJson('/api/v1/login', [
                    'identifier' => '6281234500001',
                    'password' => 'WrongPassword1',
                ])
                ->assertStatus(401);
        }

        $this->withServerVariables(['REMOTE_ADDR' => '203.0.113.77'])
            ->postJson('/api/v1/login', [
                'identifier' => '6281234500001',
                'password' => 'WrongPassword1',
            ])
            ->assertStatus(429)
            ->assertJson([
                'success' => false,
                'message' => 'Terlalu banyak percobaan, silakan coba lagi nanti.',
            ]);

        for ($i = 1; $i <= 5; $i++) {
            $this->withServerVariables(['REMOTE_ADDR' => '203.0.113.78'])
                ->postJson('/api/v1/register', [
                    'name' => 'Rate Test',
                    'phone' => '08123',
                    'password' => 'short',
                    'password_confirmation' => 'short',
                ])
                ->assertStatus(422);
        }

        $this->withServerVariables(['REMOTE_ADDR' => '203.0.113.78'])
            ->postJson('/api/v1/register', [
                'name' => 'Rate Test',
                'phone' => '08123',
                'password' => 'short',
                'password_confirmation' => 'short',
            ])
            ->assertStatus(429);
    }

    public function test_search_and_filter_endpoints_safely_handle_sql_injection_payloads(): void
    {
        $this->seed(DatabaseSeeder::class);

        $admin = User::factory()->admin()->create();
        $token = $admin->createToken('admin')->plainTextToken;
        $customer = User::factory()->create(['name' => 'Siti Normal']);
        $package = Package::where('slug', 'paket-aruna')->firstOrFail();
        Booking::factory()->forPackage($package)->create(['user_id' => $customer->id]);

        $payloads = [
            "' OR '1'='1",
            '"; DROP TABLE users; --',
            '%\' UNION SELECT password FROM users --',
            '\\_%',
        ];

        foreach ($payloads as $payload) {
            $encoded = urlencode($payload);

            $this->withToken($token)
                ->getJson('/api/v1/admin/bookings?search='.$encoded)
                ->assertStatus(200)
                ->assertJson(['success' => true]);

            $this->withToken($token)
                ->getJson('/api/v1/admin/clients?search='.$encoded)
                ->assertStatus(200)
                ->assertJson(['success' => true]);

            $this->withToken($token)
                ->getJson('/api/v1/admin/packages?search='.$encoded)
                ->assertStatus(200)
                ->assertJson(['success' => true]);

            $this->getJson('/api/v1/gallery?category='.$encoded)
                ->assertStatus(200)
                ->assertJson(['success' => true]);
        }

        $this->assertDatabaseHas('users', ['id' => $customer->id]);
        $this->assertDatabaseCount('packages', 3);
    }

    public function test_package_upload_rejects_malicious_files_oversize_and_path_traversal_strings(): void
    {
        Storage::fake('public');

        $admin = User::factory()->admin()->create();
        $token = $admin->createToken('admin')->plainTextToken;

        // 1. Disguised PHP script must be rejected
        $fakePhp = UploadedFile::fake()->create('shell.php', 10, 'application/x-php');
        $this->withToken($token)
            ->post('/api/v1/admin/packages', [
                'name' => 'Paket Uji Upload Berbahaya',
                'description' => 'Deskripsi uji keamanan upload file paket.',
                'price' => 1500000,
                'crew_count' => 4,
                'features' => ['MC (Master of Ceremony)'],
                'image' => $fakePhp,
            ], ['Accept' => 'application/json'])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['image']);

        // 2. Oversized image (> 5120 KB) must be rejected
        $oversized = UploadedFile::fake()->create('large.jpg', 5200, 'image/jpeg');
        $this->withToken($token)
            ->post('/api/v1/admin/packages', [
                'name' => 'Paket Uji Oversize',
                'description' => 'Deskripsi uji batas ukuran upload file paket.',
                'price' => 1500000,
                'crew_count' => 4,
                'features' => ['MC (Master of Ceremony)'],
                'image' => $oversized,
            ], ['Accept' => 'application/json'])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['image']);

        // 3. String path traversal must be rejected
        foreach (['../../.env', '..\\..\\secret.txt', 'javascript:alert(1)'] as $badImagePath) {
            $this->withToken($token)
                ->postJson('/api/v1/admin/packages', [
                    'name' => 'Paket Uji Traversal '.substr(md5($badImagePath), 0, 4),
                    'description' => 'Deskripsi uji path traversal gambar paket.',
                    'price' => 1500000,
                    'crew_count' => 4,
                    'features' => ['MC (Master of Ceremony)'],
                    'image' => $badImagePath,
                ])
                ->assertStatus(422)
                ->assertJsonValidationErrors(['image']);
        }

        // 4. Valid JPEG stores cleanly with hashed safe filename under packages/
        $validImage = UploadedFile::fake()->image('wedding-banner.jpg', 800, 600);
        $validRes = $this->withToken($token)
            ->post('/api/v1/admin/packages', [
                'name' => 'Paket Uji Gambar Aman',
                'description' => 'Deskripsi uji upload gambar valid WASANA.',
                'price' => 2200000,
                'crew_count' => 5,
                'features' => ['MC (Master of Ceremony)', 'Wedding Planner'],
                'image' => $validImage,
            ], ['Accept' => 'application/json'])
            ->assertStatus(201);

        $storedPath = $validRes->json('data.image');
        $this->assertNotNull($storedPath);
        $this->assertStringStartsWith('packages/', $storedPath);
        $this->assertStringNotContainsString('..', $storedPath);
        $this->assertStringNotContainsString('wedding-banner', $storedPath);
        Storage::disk('public')->assertExists($storedPath);
    }

    public function test_production_mode_hides_stack_trace_and_enforces_cors_config(): void
    {
        config()->set('app.debug', false);

        Route::middleware('api')->get('/api/v1/__test_internal_exception', function (): never {
            throw new RuntimeException('SQLSTATE[HY000]: /var/www/wasana/.env secret DB failure');
        });

        $response = $this->getJson('/api/v1/__test_internal_exception');

        $response->assertStatus(500)
            ->assertExactJson([
                'success' => false,
                'message' => 'Terjadi kesalahan pada server',
                'errors' => [],
            ]);

        $raw = (string) $response->getContent();
        $this->assertStringNotContainsString('SQLSTATE', $raw);
        $this->assertStringNotContainsString('/var/www', $raw);
        $this->assertStringNotContainsString('RuntimeException', $raw);

        $corsConfig = require base_path('config/cors.php');
        $this->assertContains('Idempotency-Key', $corsConfig['allowed_headers']);
        $this->assertContains('Authorization', $corsConfig['allowed_headers']);
        $this->assertFalse($corsConfig['supports_credentials']);
        if (config('app.env') === 'production' && empty(env('CORS_ALLOWED_ORIGINS'))) {
            $this->assertSame([], $corsConfig['allowed_origins']);
        }

        // Runtime HandleCors preflight respects whitelist and blocks untrusted origins
        config()->set('cors.allowed_origins', ['https://app.wasana.id', 'https://admin.wasana.id']);

        $allowedPreflight = $this->call('OPTIONS', '/api/v1/packages', [], [], [], [
            'HTTP_ORIGIN' => 'https://app.wasana.id',
            'HTTP_ACCESS_CONTROL_REQUEST_METHOD' => 'GET',
            'HTTP_ACCESS_CONTROL_REQUEST_HEADERS' => 'Authorization, Idempotency-Key',
        ]);
        $allowedPreflight->assertStatus(204);
        $this->assertSame('https://app.wasana.id', $allowedPreflight->headers->get('Access-Control-Allow-Origin'));

        $blockedPreflight = $this->call('OPTIONS', '/api/v1/packages', [], [], [], [
            'HTTP_ORIGIN' => 'https://untrusted.example',
            'HTTP_ACCESS_CONTROL_REQUEST_METHOD' => 'GET',
        ]);
        $this->assertNull($blockedPreflight->headers->get('Access-Control-Allow-Origin'));

        config()->set('cors.allowed_origins', []);
        $emptyProdPreflight = $this->call('OPTIONS', '/api/v1/packages', [], [], [], [
            'HTTP_ORIGIN' => 'https://untrusted.example',
            'HTTP_ACCESS_CONTROL_REQUEST_METHOD' => 'GET',
        ]);
        $this->assertNull($emptyProdPreflight->headers->get('Access-Control-Allow-Origin'));
    }

    public function test_production_env_configs_evaluate_cors_sanctum_expiration_and_log_retention(): void
    {
        $evaluateConfig = function (array $envOverrides): array {
            $keys = ['APP_ENV', 'CORS_ALLOWED_ORIGINS', 'SANCTUM_TOKEN_EXPIRATION', 'LOG_DAILY_DAYS'];
            $backup = [];
            foreach ($keys as $key) {
                $backup[$key] = [
                    'has_env' => array_key_exists($key, $_ENV),
                    'env' => $_ENV[$key] ?? null,
                    'has_server' => array_key_exists($key, $_SERVER),
                    'server' => $_SERVER[$key] ?? null,
                    'getenv' => getenv($key),
                ];

                if (array_key_exists($key, $envOverrides)) {
                    $val = $envOverrides[$key];
                    $_ENV[$key] = $val;
                    $_SERVER[$key] = $val;
                    putenv($key.'='.$val);
                } else {
                    unset($_ENV[$key], $_SERVER[$key]);
                    putenv($key);
                }
            }

            Env::enablePutenv();

            try {
                $cors = require base_path('config/cors.php');
                $sanctum = require base_path('config/sanctum.php');
                $logging = require base_path('config/logging.php');

                return [
                    'cors_allowed_origins' => $cors['allowed_origins'],
                    'sanctum_expiration' => $sanctum['expiration'],
                    'daily_max_files' => $logging['channels']['daily']['max_files'],
                ];
            } finally {
                foreach ($keys as $key) {
                    $prev = $backup[$key];
                    if ($prev['has_env']) {
                        $_ENV[$key] = $prev['env'];
                    } else {
                        unset($_ENV[$key]);
                    }
                    if ($prev['has_server']) {
                        $_SERVER[$key] = $prev['server'];
                    } else {
                        unset($_SERVER[$key]);
                    }
                    if ($prev['getenv'] !== false) {
                        putenv($key.'='.$prev['getenv']);
                    } else {
                        putenv($key);
                    }
                }
                Env::enablePutenv();
            }
        };

        $defaultProd = $evaluateConfig([
            'APP_ENV' => 'production',
            'CORS_ALLOWED_ORIGINS' => '',
        ]);
        $this->assertSame([], $defaultProd['cors_allowed_origins']);
        $this->assertSame(43200, $defaultProd['sanctum_expiration']);
        $this->assertSame(14, (int) $defaultProd['daily_max_files']);

        $configuredProd = $evaluateConfig([
            'APP_ENV' => 'production',
            'CORS_ALLOWED_ORIGINS' => ' https://app.wasana.id/ , https://admin.wasana.id ',
            'SANCTUM_TOKEN_EXPIRATION' => '720',
            'LOG_DAILY_DAYS' => '30',
        ]);
        $this->assertSame(['https://app.wasana.id', 'https://admin.wasana.id'], $configuredProd['cors_allowed_origins']);
        $this->assertSame(720, $configuredProd['sanctum_expiration']);
        $this->assertSame(30, (int) $configuredProd['daily_max_files']);

        $emptyExpirationProd = $evaluateConfig([
            'APP_ENV' => 'production',
            'SANCTUM_TOKEN_EXPIRATION' => '',
        ]);
        $this->assertSame(43200, $emptyExpirationProd['sanctum_expiration']);

        $prodTemplate = (string) file_get_contents(base_path('.env.production.example'));
        $this->assertStringContainsString('APP_ENV=production', $prodTemplate);
        $this->assertStringContainsString('APP_DEBUG=false', $prodTemplate);
        $this->assertStringContainsString('SANCTUM_TOKEN_EXPIRATION=43200', $prodTemplate);
        $this->assertStringContainsString('LOG_DAILY_DAYS=30', $prodTemplate);
        $this->assertStringContainsString('CORS_ALLOWED_ORIGINS=', $prodTemplate);
    }

    public function test_core_endpoints_remain_free_of_n_plus_one_queries(): void
    {
        $this->seed(DatabaseSeeder::class);

        $admin = User::factory()->admin()->create();
        $adminToken = $admin->createToken('admin')->plainTextToken;

        // Add extra packages, gallery items, customers, and bookings to amplify any N+1 issue
        Package::factory()->count(5)->create()->each(function (Package $pkg): void {
            $pkg->features()->createMany([
                ['feature_name' => 'Fitur A', 'sort_order' => 1],
                ['feature_name' => 'Fitur B', 'sort_order' => 2],
            ]);
        });
        Gallery::factory()->count(6)->create(['is_active' => true]);

        $customers = User::factory()->count(6)->create();
        $aruna = Package::where('slug', 'paket-aruna')->firstOrFail();

        foreach ($customers as $idx => $customer) {
            for ($copy = 1; $copy <= 2; $copy++) {
                Booking::factory()->forPackage($aruna)->create([
                    'user_id' => $customer->id,
                    'booking_code' => 'WSN-20261229-Q'.$idx.'B'.$copy,
                    'event_date' => now('Asia/Jakarta')->addDays(15 + $idx)->format('Y-m-d'),
                ]);
            }
        }

        // Measure query counts with DB query log
        $customerToken = $customers->first()->createToken('customer-q')->plainTextToken;
        $counts = [];
        $endpoints = [
            'public_packages' => fn () => $this->getJson('/api/v1/packages')->assertStatus(200),
            'public_gallery' => fn () => $this->getJson('/api/v1/gallery')->assertStatus(200),
            'customer_my_bookings' => fn () => $this->asToken($customerToken)->getJson('/api/v1/my-bookings')->assertStatus(200),
            'admin_dashboard' => fn () => $this->asToken($adminToken)->getJson('/api/v1/admin/dashboard')->assertStatus(200),
            'admin_bookings' => fn () => $this->asToken($adminToken)->getJson('/api/v1/admin/bookings')->assertStatus(200),
            'admin_clients' => fn () => $this->asToken($adminToken)->getJson('/api/v1/admin/clients')->assertStatus(200),
        ];

        foreach ($endpoints as $key => $call) {
            DB::flushQueryLog();
            DB::enableQueryLog();
            $call();
            $counts[$key] = count(DB::getQueryLog());
            DB::disableQueryLog();
        }

        $this->assertLessThanOrEqual(3, $counts['public_packages']);
        $this->assertLessThanOrEqual(3, $counts['public_gallery']);
        $this->assertLessThanOrEqual(7, $counts['customer_my_bookings']);
        $this->assertLessThanOrEqual(10, $counts['admin_dashboard']);
        $this->assertLessThanOrEqual(10, $counts['admin_bookings']);
        $this->assertLessThanOrEqual(10, $counts['admin_clients']);
    }

    private function asToken(string $token): static
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken($token);
    }
}
