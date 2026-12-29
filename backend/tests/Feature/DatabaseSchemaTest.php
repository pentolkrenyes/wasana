<?php

namespace Tests\Feature;

use App\Enums\BookingStatus;
use App\Enums\UserRole;
use App\Models\AppSetting;
use App\Models\Booking;
use App\Models\BookingStatusLog;
use App\Models\Gallery;
use App\Models\Package;
use App\Models\PackageFeature;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class DatabaseSchemaTest extends TestCase
{
    use RefreshDatabase;

    public function test_seeders_populate_packages_settings_and_gallery_without_duplication(): void
    {
        $this->seed(DatabaseSeeder::class);
        $this->seed(DatabaseSeeder::class);

        $this->assertSame(3, Package::count());
        $this->assertSame(32, PackageFeature::count());
        $this->assertSame(7, AppSetting::count());
        $this->assertSame(3, Gallery::count());

        $aruna = Package::with('features')->where('slug', 'paket-aruna')->firstOrFail();
        $this->assertSame('Paket Aruna', $aruna->name);
        $this->assertSame(1500000, $aruna->price);
        $this->assertSame(4, $aruna->crew_count);
        $this->assertCount(10, $aruna->features);
        $this->assertSame('MC (Master of Ceremony)', $aruna->features->first()->feature_name);
        $this->assertSame('Konsultasi dan pendampingan gratis', $aruna->features->last()->feature_name);

        $maheswara = Package::with('features')->where('slug', 'paket-maheswara')->firstOrFail();
        $this->assertSame(2000000, $maheswara->price);
        $this->assertSame(5, $maheswara->crew_count);
        $this->assertCount(10, $maheswara->features);

        $paramita = Package::with('features')->where('slug', 'paket-paramita')->firstOrFail();
        $this->assertSame(2500000, $paramita->price);
        $this->assertSame(6, $paramita->crew_count);
        $this->assertCount(12, $paramita->features);
        $this->assertSame('Gratis bubble guns', $paramita->features->get(7)->feature_name);

        $this->assertSame(
            '6285869757356',
            AppSetting::where('setting_key', 'whatsapp_number')->value('setting_value'),
        );
    }

    public function test_booking_snapshot_and_eloquent_relationships_remain_intact_after_package_changes(): void
    {
        $this->seed(DatabaseSeeder::class);

        $customer = User::factory()->create();
        $admin = User::factory()->admin()->create();
        $package = Package::with('features')->where('slug', 'paket-paramita')->firstOrFail();

        $booking = Booking::create(array_merge([
            'booking_code' => 'WSN20261229ABCD',
            'user_id' => $customer->id,
            'package_id' => $package->id,
            'bride_name' => 'Aulia',
            'groom_name' => 'Bima',
            'phone' => $customer->phone,
            'event_type' => 'Pernikahan',
            'event_date' => now()->addMonth()->format('Y-m-d'),
            'event_time' => '09:00:00',
            'venue' => 'Pendopo Agung',
            'venue_address' => 'Jl. Merdeka No. 10, Yogyakarta',
            'notes' => 'Mohon koordinasi H-7',
            'status' => BookingStatus::Pending,
        ], Booking::buildPackageSnapshot($package)));

        $log = BookingStatusLog::create([
            'booking_id' => $booking->id,
            'changed_by' => $customer->id,
            'old_status' => null,
            'new_status' => BookingStatus::Pending,
            'note' => 'Booking dibuat oleh customer',
        ]);

        // Admin edits package price and soft-deletes package.
        $package->update(['name' => 'Paket Paramita Baru', 'price' => 3200000]);
        $package->delete();

        $booking->refresh();
        $this->assertSame('Paket Paramita', $booking->package_name_snapshot);
        $this->assertSame(2500000, $booking->package_price_snapshot);
        $this->assertCount(12, $booking->package_features_snapshot);
        $this->assertTrue($booking->user->is($customer));
        $this->assertTrue($booking->package->is($package));
        $this->assertCount(1, $booking->statusLogs);
        $this->assertTrue($log->changer->is($customer));
        $this->assertCount(1, $customer->bookings);
        $this->assertTrue($admin->isAdmin());
    }

    public function test_foreign_keys_reject_invalid_references_and_protect_booking_history(): void
    {
        $this->seed(DatabaseSeeder::class);
        $customer = User::factory()->create();
        $package = Package::firstOrFail();

        try {
            Booking::create(array_merge([
                'booking_code' => 'WSN20261229FAIL',
                'user_id' => 999999,
                'package_id' => $package->id,
                'bride_name' => 'Sari',
                'groom_name' => 'Raka',
                'phone' => '6281234567890',
                'event_type' => 'Akad',
                'event_date' => now()->addMonth()->format('Y-m-d'),
                'event_time' => '08:00:00',
                'venue' => 'Gedung Serbaguna',
                'venue_address' => 'Jl. Sudirman No. 1',
                'status' => BookingStatus::Pending,
            ], Booking::buildPackageSnapshot($package)));

            $this->fail('Expected QueryException for nonexistent user_id.');
        } catch (QueryException $e) {
            $this->assertNotEmpty($e->getMessage());
        }

        $booking = Booking::factory()->forPackage($package)->create([
            'user_id' => $customer->id,
        ]);

        BookingStatusLog::create([
            'booking_id' => $booking->id,
            'changed_by' => $customer->id,
            'old_status' => null,
            'new_status' => BookingStatus::Pending,
        ]);

        $this->expectException(QueryException::class);
        $customer->delete();
    }

    public function test_admin_seeder_skips_without_env_password_and_create_admin_command_works(): void
    {
        config(['wasana.admin_seed.password' => null]);
        $this->seed(DatabaseSeeder::class);

        $this->assertSame(0, User::where('role', UserRole::Admin)->count());

        $this->artisan('wasana:create-admin')
            ->expectsQuestion('Nama lengkap admin', 'Admin Utama WASANA')
            ->expectsQuestion('Nomor WhatsApp admin (contoh: 085869757356 atau 6285869757356)', '0858 6975 7356')
            ->expectsQuestion('Email admin (kosongkan jika tidak menggunakan email)', 'admin@wasana.test')
            ->expectsQuestion('Password admin (minimal 8 karakter)', 'S3curePass!123')
            ->expectsQuestion('Konfirmasi password admin', 'S3curePass!123')
            ->assertExitCode(0);

        $admin = User::where('phone', '6285869757356')->firstOrFail();
        $this->assertSame(UserRole::Admin, $admin->role);
        $this->assertSame('admin@wasana.test', $admin->email);
        $this->assertTrue(Hash::check('S3curePass!123', $admin->password));
        $this->assertNotSame('S3curePass!123', $admin->password);
    }

    public function test_booking_status_transition_rules_match_mvp_contract(): void
    {
        $this->assertTrue(BookingStatus::Pending->canTransitionTo(BookingStatus::Contacted));
        $this->assertTrue(BookingStatus::Confirmed->canTransitionTo(BookingStatus::Completed));
        $this->assertTrue(BookingStatus::Confirmed->canTransitionTo(BookingStatus::Cancelled));
        $this->assertFalse(BookingStatus::Completed->canTransitionTo(BookingStatus::Confirmed));
        $this->assertFalse(BookingStatus::Cancelled->canTransitionTo(BookingStatus::Pending));
        $this->assertTrue(BookingStatus::Completed->isTerminal());
        $this->assertTrue(BookingStatus::Cancelled->isTerminal());
    }
}
