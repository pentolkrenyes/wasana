<?php

namespace Tests\Feature;

use App\Enums\BookingStatus;
use App\Enums\UserRole;
use App\Models\Booking;
use App\Models\Package;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class AdminApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_dashboard_requires_admin_and_returns_accurate_database_statistics(): void
    {
        $this->seed(DatabaseSeeder::class);

        $this->getJson('/api/v1/admin/dashboard')->assertStatus(401);

        $customer1 = User::factory()->create(['name' => 'Klien Satu']);
        $customer2 = User::factory()->create(['name' => 'Klien Dua']);
        $admin = User::factory()->admin()->create();

        $customerToken = $customer1->createToken('customer')->plainTextToken;
        $adminToken = $admin->createToken('admin')->plainTextToken;

        $this->asToken($customerToken)
            ->getJson('/api/v1/admin/dashboard')
            ->assertStatus(403);

        $aruna = Package::where('slug', 'paket-aruna')->firstOrFail();
        $maheswara = Package::where('slug', 'paket-maheswara')->firstOrFail();
        Package::factory()->inactive()->create();

        $today = now('Asia/Jakarta')->toDateString();
        $tomorrow = now('Asia/Jakarta')->addDay()->toDateString();
        $nextWeek = now('Asia/Jakarta')->addDays(7)->toDateString();
        $yesterday = now('Asia/Jakarta')->subDay()->toDateString();

        // Pending (not upcoming)
        Booking::factory()->forPackage($aruna)->create([
            'user_id' => $customer1->id,
            'booking_code' => 'WSN-20261229-PEND01',
            'event_date' => $tomorrow,
            'status' => BookingStatus::Pending,
        ]);

        // Contacted
        Booking::factory()->forPackage($aruna)->create([
            'user_id' => $customer1->id,
            'booking_code' => 'WSN-20261229-CONT01',
            'event_date' => $tomorrow,
            'status' => BookingStatus::Contacted,
        ]);

        // Cancelled (not counted as active or upcoming)
        Booking::factory()->forPackage($aruna)->create([
            'user_id' => $customer2->id,
            'booking_code' => 'WSN-20261229-CANC01',
            'event_date' => $tomorrow,
            'status' => BookingStatus::Cancelled,
        ]);

        // Confirmed today (Asia/Jakarta) -> counts as upcoming
        Booking::factory()->forPackage($maheswara)->create([
            'user_id' => $customer1->id,
            'booking_code' => 'WSN-20261229-CONF01',
            'event_date' => $today,
            'event_time' => '10:00:00',
            'status' => BookingStatus::Confirmed,
        ]);

        // Confirmed next week -> counts as upcoming
        Booking::factory()->forPackage($maheswara)->create([
            'user_id' => $customer2->id,
            'booking_code' => 'WSN-20261229-CONF02',
            'event_date' => $nextWeek,
            'event_time' => '09:00:00',
            'status' => BookingStatus::Confirmed,
        ]);

        // Confirmed yesterday -> past event, not counted as upcoming
        Booking::factory()->forPackage($aruna)->create([
            'user_id' => $customer2->id,
            'booking_code' => 'WSN-20261228-PAST01',
            'event_date' => $yesterday,
            'status' => BookingStatus::Confirmed,
        ]);

        // Completed
        Booking::factory()->forPackage($aruna)->create([
            'user_id' => $customer1->id,
            'booking_code' => 'WSN-20261227-COMP01',
            'event_date' => $yesterday,
            'status' => BookingStatus::Completed,
        ]);

        $response = $this->asToken($adminToken)
            ->getJson('/api/v1/admin/dashboard')
            ->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Ringkasan dashboard admin berhasil diambil',
                'data' => [
                    'statistics' => [
                        'total_clients' => 2,
                        'total_bookings' => 7,
                        'active_bookings' => 6,
                        'pending_bookings' => 1,
                        'contacted_bookings' => 1,
                        'negotiation_bookings' => 0,
                        'waiting_confirmation_bookings' => 0,
                        'confirmed_bookings' => 3,
                        'completed_bookings' => 1,
                        'cancelled_bookings' => 1,
                        'upcoming_events' => 2,
                        'active_packages' => 3,
                    ],
                ],
                'meta' => null,
            ])
            ->assertJsonCount(7, 'data.status_summary')
            ->assertJsonCount(5, 'data.recent_bookings')
            ->assertJsonCount(2, 'data.upcoming_events')
            ->assertJsonMissingPath('data.statistics.total_revenue')
            ->assertJsonMissingPath('data.statistics.revenue');

        // Recent bookings ordered newest first (latest created is COMP01 -> PAST01 -> ...)
        $recentCodes = array_column($response->json('data.recent_bookings'), 'booking_code');
        $this->assertSame('WSN-20261227-COMP01', $recentCodes[0]);

        // Upcoming events ordered chronologically (today CONF01 before nextWeek CONF02)
        $upcomingCodes = array_column($response->json('data.upcoming_events'), 'booking_code');
        $this->assertSame(['WSN-20261229-CONF01', 'WSN-20261229-CONF02'], $upcomingCodes);

        // No sensitive fields leaked
        $raw = $response->getContent();
        $this->assertStringNotContainsString('password', $raw);
        $this->assertStringNotContainsString('remember_token', $raw);
        $this->assertStringNotContainsString('internal_note', $raw);
    }

    public function test_admin_package_crud_validation_snapshots_and_public_consistency(): void
    {
        $this->seed(DatabaseSeeder::class);

        $customer = User::factory()->create();
        $admin = User::factory()->admin()->create();
        $customerToken = $customer->createToken('customer')->plainTextToken;
        $adminToken = $admin->createToken('admin')->plainTextToken;

        // Customer blocked from all admin package endpoints
        $this->asToken($customerToken)->getJson('/api/v1/admin/packages')->assertStatus(403);
        $this->asToken($customerToken)->postJson('/api/v1/admin/packages', [])->assertStatus(403);
        $this->asToken($customerToken)->putJson('/api/v1/admin/packages/1', [])->assertStatus(403);
        $this->asToken($customerToken)->deleteJson('/api/v1/admin/packages/1')->assertStatus(403);

        // Invalid price (non-integer) & crew_count rejected
        $this->asToken($adminToken)
            ->postJson('/api/v1/admin/packages', [
                'name' => 'Paket Gagal',
                'description' => 'Deskripsi cukup panjang',
                'price' => 1500000.5,
                'crew_count' => 0,
                'features' => ['MC'],
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['price', 'crew_count']);

        $this->asToken($adminToken)
            ->postJson('/api/v1/admin/packages', [
                'name' => 'Paket Gagal String',
                'description' => 'Deskripsi cukup panjang',
                'price' => 'seribu',
                'crew_count' => -2,
                'features' => ['MC'],
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['price', 'crew_count']);

        // Create package succeeds and auto-generates unique slug (even for duplicate name)
        $created = $this->asToken($adminToken)
            ->postJson('/api/v1/admin/packages', [
                'name' => 'Paket Aruna',
                'description' => 'Paket spesial dengan slug unik otomatis.',
                'price' => 3500000,
                'crew_count' => 8,
                'is_active' => true,
                'features' => ['MC Profesional', 'Live Acoustic', 'Wedding Planner'],
            ])
            ->assertStatus(201)
            ->assertJson([
                'success' => true,
                'data' => [
                    'name' => 'Paket Aruna',
                    'slug' => 'paket-aruna-2',
                    'price' => 3500000,
                    'crew_count' => 8,
                    'is_active' => true,
                ],
            ]);

        $newPkgId = $created->json('data.id');

        // Admin package detail shows ordered features
        $this->asToken($adminToken)
            ->getJson("/api/v1/admin/packages/{$newPkgId}")
            ->assertStatus(200)
            ->assertJsonCount(3, 'data.features')
            ->assertJsonPath('data.features.0.feature_name', 'MC Profesional');

        // Customer creates booking on this new package
        $bookingResp = $this->asToken($customerToken)
            ->postJson('/api/v1/bookings', [
                'package_id' => $newPkgId,
                'bride_name' => 'Tari',
                'groom_name' => 'Dimas',
                'phone' => '081234567890',
                'event_type' => 'Pernikahan',
                'event_date' => now('Asia/Jakarta')->addDays(30)->format('Y-m-d'),
                'event_time' => '09:00',
                'venue' => 'Balai Kota',
                'venue_address' => 'Jl. Jenderal Sudirman No. 1',
            ])
            ->assertStatus(201);
        $bookingId = $bookingResp->json('data.id');

        // Admin updates price and features
        $this->asToken($adminToken)
            ->putJson("/api/v1/admin/packages/{$newPkgId}", [
                'name' => 'Paket Aruna Gold',
                'description' => 'Deskripsi terbaru paket Aruna Gold.',
                'price' => 4200000,
                'crew_count' => 10,
                'is_active' => true,
                'features' => ['MC Bilingual', 'Orchestra'],
            ])
            ->assertStatus(200)
            ->assertJson([
                'data' => [
                    'name' => 'Paket Aruna Gold',
                    'slug' => 'paket-aruna-gold',
                    'price' => 4200000,
                    'crew_count' => 10,
                ],
            ])
            ->assertJsonCount(2, 'data.features');

        // Public API reflects updated price and features immediately
        $this->getJson("/api/v1/packages/{$newPkgId}")
            ->assertStatus(200)
            ->assertJsonPath('data.price', 4200000)
            ->assertJsonCount(2, 'data.features');

        // Historical booking snapshot stays unchanged (3500000 and 3 original features)
        $this->asToken($customerToken)
            ->getJson("/api/v1/my-bookings/{$bookingId}")
            ->assertStatus(200)
            ->assertJson([
                'data' => [
                    'package_name_snapshot' => 'Paket Aruna',
                    'package_price_snapshot' => 3500000,
                    'package_features_snapshot' => ['MC Profesional', 'Live Acoustic', 'Wedding Planner'],
                ],
            ]);

        // Deactivate via PATCH -> excluded from Public API, still listed in Admin API
        $this->asToken($adminToken)
            ->patchJson("/api/v1/admin/packages/{$newPkgId}", ['is_active' => false])
            ->assertStatus(200)
            ->assertJsonPath('data.is_active', false);

        $this->getJson("/api/v1/packages/{$newPkgId}")->assertStatus(404);
        $this->asToken($adminToken)
            ->getJson('/api/v1/admin/packages?is_active=false')
            ->assertStatus(200)
            ->assertJsonPath('meta.total', 1);

        // DELETE archives/soft-deletes safely without breaking booking relation
        $this->asToken($adminToken)
            ->deleteJson("/api/v1/admin/packages/{$newPkgId}")
            ->assertStatus(200);

        $this->getJson("/api/v1/packages/{$newPkgId}")->assertStatus(404);
        $bookingModel = Booking::findOrFail($bookingId);
        $this->assertNotNull($bookingModel->package);
        $this->assertSame($newPkgId, $bookingModel->package->id);
        $this->assertSame(3500000, $bookingModel->package_price_snapshot);
    }

    public function test_admin_package_image_upload_validates_mime_size_and_replaces_old_image(): void
    {
        Storage::fake('public');
        $admin = User::factory()->admin()->create();
        $adminToken = $admin->createToken('admin')->plainTextToken;

        // Invalid MIME type rejected
        $badFile = UploadedFile::fake()->create('document.pdf', 100, 'application/pdf');
        $this->asToken($adminToken)
            ->post('/api/v1/admin/packages', [
                'name' => 'Paket Upload Invalid',
                'description' => 'Testing invalid file upload.',
                'price' => '1800000',
                'crew_count' => '4',
                'features' => ['MC'],
                'image' => $badFile,
            ], ['Accept' => 'application/json'])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['image']);

        // Oversized (> 5 MB) rejected
        $tooBig = UploadedFile::fake()->image('huge.png')->size(5200);
        $this->asToken($adminToken)
            ->post('/api/v1/admin/packages', [
                'name' => 'Paket Upload Besar',
                'description' => 'Testing oversized file upload.',
                'price' => '1800000',
                'crew_count' => '4',
                'features' => ['MC'],
                'image' => $tooBig,
            ], ['Accept' => 'application/json'])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['image']);

        // Valid image upload succeeds
        $firstImage = UploadedFile::fake()->image('aruna.jpg', 800, 600);
        $createResp = $this->asToken($adminToken)
            ->post('/api/v1/admin/packages', [
                'name' => 'Paket Upload Valid',
                'description' => 'Testing valid JPEG image upload.',
                'price' => '2200000',
                'crew_count' => '5',
                'is_active' => 'true',
                'features' => ['MC', 'WCC'],
                'image' => $firstImage,
            ], ['Accept' => 'application/json'])
            ->assertStatus(201);

        $pkgId = $createResp->json('data.id');
        $firstPath = $createResp->json('data.image');
        $this->assertNotNull($firstPath);
        Storage::disk('public')->assertExists($firstPath);
        $this->assertStringEndsWith('/storage/'.$firstPath, $createResp->json('data.image_url'));

        // Updating with new image stores new image and deletes old image
        $secondImage = UploadedFile::fake()->image('aruna-new.png', 800, 600);
        $updateResp = $this->asToken($adminToken)
            ->patch("/api/v1/admin/packages/{$pkgId}", [
                'image' => $secondImage,
            ], ['Accept' => 'application/json'])
            ->assertStatus(200);

        $secondPath = $updateResp->json('data.image');
        $this->assertNotSame($firstPath, $secondPath);
        Storage::disk('public')->assertMissing($firstPath);
        Storage::disk('public')->assertExists($secondPath);
    }

    public function test_admin_client_management_lists_searches_paginates_and_shows_history_without_secrets(): void
    {
        $this->seed(DatabaseSeeder::class);
        $package = Package::firstOrFail();

        $customer1 = User::factory()->create([
            'name' => 'Ayu Lestari',
            'phone' => '6281211110001',
            'email' => 'ayu@wasana.test',
        ]);
        $customer2 = User::factory()->create([
            'name' => 'Bagus Santoso',
            'phone' => '6281211110002',
            'email' => 'bagus@wasana.test',
        ]);
        $customer3 = User::factory()->create([
            'name' => 'Citra Dewi',
            'phone' => '6281211110003',
            'email' => null,
        ]);
        $admin = User::factory()->admin()->create([
            'name' => 'Super Admin',
            'phone' => '6285869757356',
            'email' => 'admin@wasana.test',
        ]);

        Booking::factory()->forPackage($package)->create([
            'user_id' => $customer1->id,
            'booking_code' => 'WSN-20261229-CLNT01',
            'status' => BookingStatus::Pending,
        ]);
        Booking::factory()->forPackage($package)->create([
            'user_id' => $customer1->id,
            'booking_code' => 'WSN-20261229-CLNT02',
            'status' => BookingStatus::Confirmed,
            'event_date' => now('Asia/Jakarta')->addDays(15)->format('Y-m-d'),
        ]);

        $customerToken = $customer1->createToken('customer')->plainTextToken;
        $adminToken = $admin->createToken('admin')->plainTextToken;

        // Guest & customer blocked
        $this->getJson('/api/v1/admin/clients')->assertStatus(401);
        $this->getJson("/api/v1/admin/clients/{$customer1->id}")->assertStatus(401);
        $this->asToken($customerToken)->getJson('/api/v1/admin/clients')->assertStatus(403);
        $this->asToken($customerToken)->getJson("/api/v1/admin/clients/{$customer1->id}")->assertStatus(403);

        // Client list returns only customers (admin excluded) and supports pagination
        $listResp = $this->asToken($adminToken)
            ->getJson('/api/v1/admin/clients?per_page=2&page=1')
            ->assertStatus(200)
            ->assertJson([
                'success' => true,
                'meta' => [
                    'current_page' => 1,
                    'per_page' => 2,
                    'total' => 3,
                    'last_page' => 2,
                ],
            ]);

        $this->assertNotContains($admin->id, array_column($listResp->json('data'), 'id'));
        $this->assertStringNotContainsString('password', $listResp->getContent());
        $this->assertStringNotContainsString('remember_token', $listResp->getContent());

        // Search by name, phone, email
        $this->asToken($adminToken)
            ->getJson('/api/v1/admin/clients?search=ayu@wasana')
            ->assertStatus(200)
            ->assertJsonPath('meta.total', 1)
            ->assertJsonPath('data.0.total_bookings', 2)
            ->assertJsonPath('data.0.latest_booking.booking_code', 'WSN-20261229-CLNT02');

        $this->asToken($adminToken)
            ->getJson('/api/v1/admin/clients?search=6281211110002')
            ->assertStatus(200)
            ->assertJsonPath('meta.total', 1)
            ->assertJsonPath('data.0.id', $customer2->id);

        $today = now('Asia/Jakarta')->toDateString();
        $this->asToken($adminToken)
            ->getJson("/api/v1/admin/clients?date_from={$today}&date_to={$today}")
            ->assertStatus(200)
            ->assertJsonPath('meta.total', 3);

        $future = now('Asia/Jakarta')->addDays(5)->toDateString();
        $this->asToken($adminToken)
            ->getJson("/api/v1/admin/clients?date_from={$future}")
            ->assertStatus(200)
            ->assertJsonPath('meta.total', 0);

        // Admin cannot be opened as a client
        $this->asToken($adminToken)
            ->getJson("/api/v1/admin/clients/{$admin->id}")
            ->assertStatus(404);

        // Client detail shows identity, status breakdown, and booking history without password/tokens
        $detailResp = $this->asToken($adminToken)
            ->getJson("/api/v1/admin/clients/{$customer1->id}")
            ->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'id' => $customer1->id,
                    'name' => 'Ayu Lestari',
                    'phone' => '6281211110001',
                    'email' => 'ayu@wasana.test',
                    'total_bookings' => 2,
                ],
            ])
            ->assertJsonCount(2, 'data.bookings')
            ->assertJsonCount(7, 'data.status_summary')
            ->assertJsonMissingPath('data.password')
            ->assertJsonMissingPath('data.remember_token');

        $this->assertStringNotContainsString('password', $detailResp->getContent());
        $this->assertStringNotContainsString('tokens', $detailResp->getContent());

        // Verify constant query count on paginated admin packages & clients (2 Sanctum auth + 3 query max, no N+1)
        User::factory()->count(8)->create();

        DB::flushQueryLog();
        DB::enableQueryLog();
        $this->asToken($adminToken)->getJson('/api/v1/admin/clients')->assertStatus(200);
        $clientQueries = count(DB::getQueryLog());
        $this->assertLessThanOrEqual(5, $clientQueries);

        DB::flushQueryLog();
        $this->asToken($adminToken)->getJson('/api/v1/admin/packages')->assertStatus(200);
        $packageQueries = count(DB::getQueryLog());
        $this->assertLessThanOrEqual(5, $packageQueries);
        DB::disableQueryLog();

        $this->assertSame(UserRole::Customer, $customer3->fresh()->role);
    }

    private function asToken(string $token): self
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken($token);
    }
}
