<?php

namespace Database\Factories;

use App\Enums\BookingStatus;
use App\Models\Booking;
use App\Models\Package;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

/**
 * @extends Factory<Booking>
 */
class BookingFactory extends Factory
{
    public function definition(): array
    {
        return [
            'booking_code' => 'WSN'.now()->format('Ymd').strtoupper(Str::random(6)),
            'idempotency_key' => null,
            'user_id' => User::factory(),
            'package_id' => Package::factory(),
            'bride_name' => fake()->firstNameFemale(),
            'groom_name' => fake()->firstNameMale(),
            'phone' => '628'.fake()->numerify('##########'),
            'event_type' => 'Pernikahan',
            'event_date' => now()->addMonths(2)->format('Y-m-d'),
            'event_time' => '09:00:00',
            'venue' => fake()->company().' Ballroom',
            'venue_address' => fake()->address(),
            'notes' => fake()->optional()->sentence(),
            'internal_note' => null,
            'package_name_snapshot' => 'Paket Aruna',
            'package_price_snapshot' => 1500000,
            'package_features_snapshot' => [
                'MC (Master of Ceremony)',
                'Wedding Planner',
            ],
            'status' => BookingStatus::Pending,
        ];
    }

    public function forPackage(Package $package): static
    {
        return $this->state(fn (array $attributes) => array_merge(
            ['package_id' => $package->id],
            Booking::buildPackageSnapshot($package),
        ));
    }
}
