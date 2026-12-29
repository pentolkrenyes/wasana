<?php

namespace Tests\Feature;

use App\Enums\BookingStatus;
use App\Models\Booking;
use App\Models\BookingStatusLog;
use App\Models\Package;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

class BookingEngineTest extends TestCase
{
    use RefreshDatabase;

    public function test_customer_can_create_booking_with_snapshot_code_and_initial_log(): void
    {
        $this->seed(DatabaseSeeder::class);

        $customer = User::factory()->create(['phone' => '6281211112222']);
        $package = Package::with('features')->where('slug', 'paket-paramita')->firstOrFail();
        $eventDate = now('Asia/Jakarta')->addDays(30)->format('Y-m-d');

        $token = $customer->createToken('mobile')->plainTextToken;

        $response = $this->withToken($token)->postJson('/api/v1/bookings', [
            'package_id' => $package->id,
            'bride_name' => 'Aulia Rahma',
            'groom_name' => 'Bima Pratama',
            'phone' => '0812-3456-7890',
            'event_type' => 'Pernikahan',
            'event_date' => $eventDate,
            'event_time' => '09:00',
            'venue' => 'Pendopo Agung',
            'venue_address' => 'Jl. Malioboro No. 10, Yogyakarta',
            'notes' => 'Mohon koordinasi H-7',
        ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Booking berhasil dibuat',
                'data' => [
                    'status' => 'pending',
                    'status_label' => 'Menunggu Diproses',
                    'bride_name' => 'Aulia Rahma',
                    'groom_name' => 'Bima Pratama',
                    'phone' => '6281234567890',
                    'event_type' => 'Pernikahan',
                    'event_date' => $eventDate,
                    'event_time' => '09:00',
                    'venue' => 'Pendopo Agung',
                    'package_id' => $package->id,
                    'package_name_snapshot' => 'Paket Paramita',
                    'package_price_snapshot' => 2500000,
                ],
                'meta' => null,
            ])
            ->assertJsonMissingPath('data.internal_note')
            ->assertJsonMissingPath('data.idempotency_key')
            ->assertJsonMissingPath('data.idempotency_hash')
            ->assertJsonMissingPath('data.confirmed_event_date');

        $bookingCode = $response->json('data.booking_code');
        $this->assertMatchesRegularExpression('/^WSN-\d{8}-[A-Z0-9]{6}$/', $bookingCode);
        $this->assertCount(12, $response->json('data.package_features_snapshot'));
        $this->assertCount(1, $response->json('data.status_logs'));

        $booking = Booking::where('booking_code', $bookingCode)->firstOrFail();
        $this->assertSame($customer->id, $booking->user_id);
        $this->assertSame(BookingStatus::Pending, $booking->status);
        $this->assertNull($booking->confirmed_event_date);

        // Mutate package price & features after booking: snapshot must stay immutable.
        $package->update(['name' => 'Paket Paramita V2', 'price' => 4000000]);
        $package->features()->delete();
        $package->features()->create(['feature_name' => 'Fitur Baru Saja', 'sort_order' => 1]);

        $this->withToken($token)
            ->getJson("/api/v1/my-bookings/{$booking->id}")
            ->assertStatus(200)
            ->assertJson([
                'data' => [
                    'package_name_snapshot' => 'Paket Paramita',
                    'package_price_snapshot' => 2500000,
                ],
            ])
            ->assertJsonCount(12, 'data.package_features_snapshot');
    }

    public function test_guest_and_admin_cannot_create_customer_booking(): void
    {
        $this->seed(DatabaseSeeder::class);
        $package = Package::firstOrFail();
        $payload = $this->validBookingPayload($package->id);

        $this->postJson('/api/v1/bookings', $payload)->assertStatus(401);

        $admin = User::factory()->admin()->create();
        $adminToken = $admin->createToken('admin')->plainTextToken;

        $this->asToken($adminToken)
            ->postJson('/api/v1/bookings', $payload)
            ->assertStatus(403);
    }

    public function test_booking_validation_rejects_inactive_nonexistent_past_date_missing_and_tampered_fields(): void
    {
        $this->seed(DatabaseSeeder::class);
        $customer = User::factory()->create();
        $token = $customer->createToken('mobile')->plainTextToken;

        $activePackage = Package::firstOrFail();
        $inactivePackage = Package::factory()->inactive()->create();
        $softDeletedPackage = Package::factory()->create();
        $softDeletedPackage->delete();

        // Inactive & soft-deleted & nonexistent packages rejected
        $this->withToken($token)
            ->postJson('/api/v1/bookings', $this->validBookingPayload($inactivePackage->id))
            ->assertStatus(422)
            ->assertJsonValidationErrors(['package_id']);

        $this->withToken($token)
            ->postJson('/api/v1/bookings', $this->validBookingPayload($softDeletedPackage->id))
            ->assertStatus(422)
            ->assertJsonValidationErrors(['package_id']);

        $this->withToken($token)
            ->postJson('/api/v1/bookings', $this->validBookingPayload(999999))
            ->assertStatus(422)
            ->assertJsonValidationErrors(['package_id']);

        // Past date rejected
        $pastPayload = $this->validBookingPayload($activePackage->id);
        $pastPayload['event_date'] = now('Asia/Jakarta')->subDay()->format('Y-m-d');
        $this->withToken($token)
            ->postJson('/api/v1/bookings', $pastPayload)
            ->assertStatus(422)
            ->assertJsonValidationErrors(['event_date']);

        // Missing required fields rejected
        $this->withToken($token)
            ->postJson('/api/v1/bookings', [])
            ->assertStatus(422)
            ->assertJsonValidationErrors([
                'package_id',
                'bride_name',
                'groom_name',
                'phone',
                'event_type',
                'event_date',
                'event_time',
                'venue',
                'venue_address',
            ]);

        // Tampering with status, price, user_id, booking_code, or internal_note rejected
        $otherUser = User::factory()->create();
        $tampered = array_merge($this->validBookingPayload($activePackage->id), [
            'status' => 'confirmed',
            'price' => 100,
            'package_price_snapshot' => 100,
            'user_id' => $otherUser->id,
            'booking_code' => 'WSN-FAKE-000001',
            'internal_note' => 'Bypass attempt',
        ]);

        $this->withToken($token)
            ->postJson('/api/v1/bookings', $tampered)
            ->assertStatus(422)
            ->assertJsonValidationErrors([
                'status',
                'price',
                'package_price_snapshot',
                'user_id',
                'booking_code',
                'internal_note',
            ]);

        $this->assertSame(0, Booking::count());
    }

    public function test_customer_only_sees_own_bookings_and_gets_404_for_others_without_internal_note(): void
    {
        $this->seed(DatabaseSeeder::class);
        $package = Package::firstOrFail();

        $customerA = User::factory()->create();
        $customerB = User::factory()->create();

        $bookingA = Booking::factory()->forPackage($package)->create([
            'user_id' => $customerA->id,
            'internal_note' => 'Catatan rahasia admin untuk A',
        ]);
        $bookingB = Booking::factory()->forPackage($package)->create([
            'user_id' => $customerB->id,
            'internal_note' => 'Catatan rahasia admin untuk B',
        ]);

        $tokenA = $customerA->createToken('mobile-a')->plainTextToken;

        $listResponse = $this->withToken($tokenA)
            ->getJson('/api/v1/my-bookings')
            ->assertStatus(200)
            ->assertJsonPath('meta.total', 1);

        $this->assertSame([$bookingA->id], array_column($listResponse->json('data'), 'id'));
        $this->assertArrayNotHasKey('internal_note', $listResponse->json('data.0'));
        $this->assertStringNotContainsString('Catatan rahasia admin', $listResponse->getContent());

        // Customer A can inspect own booking without internal_note
        $this->withToken($tokenA)
            ->getJson("/api/v1/my-bookings/{$bookingA->id}")
            ->assertStatus(200)
            ->assertJsonMissingPath('data.internal_note');

        // Customer A filtering by status and event_date works
        $this->withToken($tokenA)
            ->getJson('/api/v1/my-bookings?status=confirmed')
            ->assertStatus(200)
            ->assertJsonPath('meta.total', 0);

        $this->withToken($tokenA)
            ->getJson('/api/v1/my-bookings?status=pending&per_page=5')
            ->assertStatus(200)
            ->assertJsonPath('meta.total', 1);

        // Customer A gets 404 when requesting Customer B booking
        $this->withToken($tokenA)
            ->getJson("/api/v1/my-bookings/{$bookingB->id}")
            ->assertStatus(404);
    }

    public function test_idempotency_key_handles_replay_payload_mismatch_and_distinct_keys(): void
    {
        $this->seed(DatabaseSeeder::class);
        $package = Package::firstOrFail();
        $customer = User::factory()->create();
        $token = $customer->createToken('mobile')->plainTextToken;

        $payload = $this->validBookingPayload($package->id);
        $key1 = (string) Str::uuid();
        $key2 = (string) Str::uuid();

        // First request creates booking
        $first = $this->withToken($token)
            ->withHeaders(['Idempotency-Key' => $key1])
            ->postJson('/api/v1/bookings', $payload)
            ->assertStatus(201);

        $firstId = $first->json('data.id');
        $firstCode = $first->json('data.booking_code');

        // Replay with same key and identical payload returns same booking without creating duplicate
        $replay = $this->withToken($token)
            ->withHeaders(['Idempotency-Key' => $key1])
            ->postJson('/api/v1/bookings', $payload)
            ->assertStatus(200);

        $this->assertSame($firstId, $replay->json('data.id'));
        $this->assertSame($firstCode, $replay->json('data.booking_code'));
        $this->assertSame(1, Booking::count());

        // Same key with modified payload returns 409 Conflict
        $differentPayload = $payload;
        $differentPayload['venue'] = 'Gedung Berbeda';

        $this->withToken($token)
            ->withHeaders(['Idempotency-Key' => $key1])
            ->postJson('/api/v1/bookings', $differentPayload)
            ->assertStatus(409)
            ->assertJson([
                'success' => false,
                'code' => 'IDEMPOTENCY_CONFLICT',
            ]);
        $this->assertSame(1, Booking::count());

        // Different key creates a second booking
        $second = $this->withToken($token)
            ->withHeaders(['Idempotency-Key' => $key2])
            ->postJson('/api/v1/bookings', $differentPayload)
            ->assertStatus(201);

        $this->assertNotSame($firstId, $second->json('data.id'));
        $this->assertNotSame($firstCode, $second->json('data.booking_code'));
        $this->assertSame(2, Booking::count());

        // A different customer can use the same Idempotency-Key independently
        $otherCustomer = User::factory()->create();
        $otherToken = $otherCustomer->createToken('mobile-other')->plainTextToken;
        $this->asToken($otherToken)
            ->withHeaders(['Idempotency-Key' => $key1])
            ->postJson('/api/v1/bookings', $payload)
            ->assertStatus(201);
        $this->assertSame(3, Booking::count());
    }

    public function test_admin_can_list_search_filter_view_and_transition_booking_status(): void
    {
        $this->seed(DatabaseSeeder::class);
        $package = Package::firstOrFail();

        $customer = User::factory()->create(['name' => 'Siti Aminah', 'phone' => '6281200001111']);
        $admin = User::factory()->admin()->create();
        $customerToken = $customer->createToken('customer')->plainTextToken;
        $adminToken = $admin->createToken('admin')->plainTextToken;

        $booking = Booking::factory()->forPackage($package)->create([
            'user_id' => $customer->id,
            'booking_code' => 'WSN-20270501-ABC123',
            'bride_name' => 'Nadia Putri',
            'groom_name' => 'Rizky Akbar',
            'event_date' => '2027-05-01',
            'status' => BookingStatus::Pending,
            'internal_note' => 'Catatan awal admin',
        ]);
        BookingStatusLog::create([
            'booking_id' => $booking->id,
            'changed_by' => $customer->id,
            'old_status' => null,
            'new_status' => BookingStatus::Pending,
        ]);

        // Customer blocked from admin endpoints
        $this->asToken($customerToken)->getJson('/api/v1/admin/bookings')->assertStatus(403);
        $this->asToken($customerToken)->getJson("/api/v1/admin/bookings/{$booking->id}")->assertStatus(403);
        $this->asToken($customerToken)->patchJson("/api/v1/admin/bookings/{$booking->id}/status", [
            'status' => 'contacted',
        ])->assertStatus(403);

        // Admin search & filter
        $this->asToken($adminToken)
            ->getJson('/api/v1/admin/bookings?search=NADIA&status=pending&date_from=2027-05-01&date_to=2027-05-01')
            ->assertStatus(200)
            ->assertJsonPath('meta.total', 1)
            ->assertJsonPath('data.0.internal_note', 'Catatan awal admin')
            ->assertJsonPath('data.0.customer.id', $customer->id);

        $this->asToken($adminToken)
            ->getJson('/api/v1/admin/bookings?search=ABC123')
            ->assertStatus(200)
            ->assertJsonPath('meta.total', 1);

        // Valid transitions: pending -> contacted -> confirmed -> completed
        $this->asToken($adminToken)
            ->patchJson("/api/v1/admin/bookings/{$booking->id}/status", [
                'status' => 'contacted',
                'note' => 'Sudah dihubungi via WA',
                'internal_note' => 'Klien responsif, lanjut cek tanggal',
            ])
            ->assertStatus(200)
            ->assertJson([
                'data' => [
                    'status' => 'contacted',
                    'internal_note' => 'Klien responsif, lanjut cek tanggal',
                ],
            ]);

        $this->asToken($adminToken)
            ->patchJson("/api/v1/admin/bookings/{$booking->id}/status", [
                'status' => 'confirmed',
                'note' => 'Jadwal disetujui',
            ])
            ->assertStatus(200)
            ->assertJsonPath('data.status', 'confirmed');

        // Confirmed -> cancelled without note must fail (422)
        $this->asToken($adminToken)
            ->patchJson("/api/v1/admin/bookings/{$booking->id}/status", [
                'status' => 'cancelled',
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['note']);

        // Confirmed -> completed succeeds
        $this->asToken($adminToken)
            ->patchJson("/api/v1/admin/bookings/{$booking->id}/status", [
                'status' => 'completed',
                'note' => 'Acara berjalan lancar',
            ])
            ->assertStatus(200)
            ->assertJsonPath('data.status', 'completed');

        // Terminal status cannot transition back
        $this->asToken($adminToken)
            ->patchJson("/api/v1/admin/bookings/{$booking->id}/status", [
                'status' => 'confirmed',
            ])
            ->assertStatus(422);

        $logs = $booking->fresh()->statusLogs;
        $this->assertCount(4, $logs);
        $this->assertSame($admin->id, $logs->last()->changed_by);
        $this->assertSame(BookingStatus::Confirmed, $logs->last()->old_status);
        $this->assertSame(BookingStatus::Completed, $logs->last()->new_status);

        // Customer still cannot see internal_note
        $this->asToken($customerToken)
            ->getJson("/api/v1/my-bookings/{$booking->id}")
            ->assertStatus(200)
            ->assertJsonMissingPath('data.internal_note');
    }

    public function test_double_booking_protection_enforces_single_confirmed_booking_per_date(): void
    {
        $this->seed(DatabaseSeeder::class);
        $package = Package::firstOrFail();

        $customer1 = User::factory()->create();
        $customer2 = User::factory()->create();
        $admin = User::factory()->admin()->create();

        $token1 = $customer1->createToken('c1')->plainTextToken;
        $token2 = $customer2->createToken('c2')->plainTextToken;
        $adminToken = $admin->createToken('admin')->plainTextToken;

        $eventDate = now('Asia/Jakarta')->addDays(45)->format('Y-m-d');

        // Two pending bookings on the same date are allowed
        $b1 = $this->asToken($token1)->postJson('/api/v1/bookings', $this->validBookingPayload($package->id, $eventDate))
            ->assertStatus(201)->json('data.id');
        $b2 = $this->asToken($token2)->postJson('/api/v1/bookings', $this->validBookingPayload($package->id, $eventDate))
            ->assertStatus(201)->json('data.id');

        // Admin confirms first booking
        $this->asToken($adminToken)
            ->patchJson("/api/v1/admin/bookings/{$b1}/status", [
                'status' => 'confirmed',
                'note' => 'Booking pertama dikonfirmasi',
            ])
            ->assertStatus(200);

        $beforeConflictLogsCount = Booking::findOrFail($b2)->statusLogs()->count();

        // Admin cannot confirm second booking on same date -> 409 Conflict, no status/log mutation
        $this->asToken($adminToken)
            ->patchJson("/api/v1/admin/bookings/{$b2}/status", [
                'status' => 'confirmed',
                'note' => 'Mencoba konfirmasi tanggal bentrok',
            ])
            ->assertStatus(409)
            ->assertJson([
                'success' => false,
                'message' => 'Tanggal acara sudah dipesan',
                'code' => 'BOOKING_DATE_CONFLICT',
            ]);

        $booking2 = Booking::findOrFail($b2);
        $this->assertSame(BookingStatus::Pending, $booking2->status);
        $this->assertNull($booking2->confirmed_event_date);
        $this->assertSame($beforeConflictLogsCount, $booking2->statusLogs()->count());

        // Database unique constraint also enforces one confirmed_event_date directly at SQL level
        try {
            Booking::factory()->forPackage($package)->create([
                'user_id' => $customer2->id,
                'event_date' => $eventDate,
                'status' => BookingStatus::Confirmed,
            ]);
            $this->fail('Expected QueryException due to confirmed_event_date unique constraint.');
        } catch (QueryException $e) {
            $this->assertNotEmpty($e->getMessage());
        }

        // Cancelling the confirmed booking (with required reason) releases the date slot
        $this->asToken($adminToken)
            ->patchJson("/api/v1/admin/bookings/{$b1}/status", [
                'status' => 'cancelled',
                'note' => 'Klien membatalkan jadwal',
            ])
            ->assertStatus(200);

        $this->assertNull(Booking::findOrFail($b1)->confirmed_event_date);

        // Now second booking can be confirmed cleanly
        $this->asToken($adminToken)
            ->patchJson("/api/v1/admin/bookings/{$b2}/status", [
                'status' => 'confirmed',
                'note' => 'Tanggal kini tersedia dan dikonfirmasi',
            ])
            ->assertStatus(200)
            ->assertJsonPath('data.status', 'confirmed');

        // Completed booking also releases the date lock
        $this->asToken($adminToken)
            ->patchJson("/api/v1/admin/bookings/{$b2}/status", [
                'status' => 'completed',
                'note' => 'Acara selesai',
            ])
            ->assertStatus(200)
            ->assertJsonPath('data.status', 'completed');

        $this->assertNull(Booking::findOrFail($b2)->confirmed_event_date);

        $b3 = $this->asToken($token1)->postJson('/api/v1/bookings', $this->validBookingPayload($package->id, $eventDate))
            ->assertStatus(201)->json('data.id');
        $this->asToken($adminToken)
            ->patchJson("/api/v1/admin/bookings/{$b3}/status", [
                'status' => 'confirmed',
                'note' => 'Slot dapat dikonfirmasi setelah acara sebelumnya selesai',
            ])
            ->assertStatus(200)
            ->assertJsonPath('data.status', 'confirmed');
    }

    private function asToken(string $token): self
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken($token);
    }

    /**
     * @return array<string, mixed>
     */
    private function validBookingPayload(int $packageId, ?string $eventDate = null): array
    {
        return [
            'package_id' => $packageId,
            'bride_name' => 'Dewi Lestari',
            'groom_name' => 'Arif Nugroho',
            'phone' => '081234567890',
            'event_type' => 'Pernikahan',
            'event_date' => $eventDate ?? now('Asia/Jakarta')->addDays(20)->format('Y-m-d'),
            'event_time' => '09:00',
            'venue' => 'Gedung Graha Saba',
            'venue_address' => 'Jl. Letjen Suprapto No. 80, Surakarta',
            'notes' => 'Mohon koordinasi awal',
        ];
    }
}
