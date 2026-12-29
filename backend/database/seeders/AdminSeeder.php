<?php

namespace Database\Seeders;

use App\Enums\UserRole;
use App\Models\User;
use App\Support\PhoneNormalizer;
use Illuminate\Database\Seeder;

class AdminSeeder extends Seeder
{
    public function run(): void
    {
        $name = trim((string) config('wasana.admin_seed.name'));
        $rawPhone = trim((string) config('wasana.admin_seed.phone'));
        $rawEmail = trim((string) config('wasana.admin_seed.email'));
        $password = (string) config('wasana.admin_seed.password');

        if ($password === '' || $rawPhone === '') {
            $this->command?->info(
                'AdminSeeder dilewati: set ADMIN_SEED_PHONE dan ADMIN_SEED_PASSWORD pada environment atau jalankan "php artisan wasana:create-admin".'
            );

            return;
        }

        if (mb_strlen($password) < 8) {
            throw new \InvalidArgumentException('ADMIN_SEED_PASSWORD minimal harus 8 karakter.');
        }

        $phone = PhoneNormalizer::normalize($rawPhone);
        $email = $rawEmail !== '' ? mb_strtolower($rawEmail) : null;

        User::updateOrCreate(
            ['phone' => $phone],
            [
                'name' => $name !== '' ? $name : 'Admin WASANA',
                'email' => $email,
                'password' => $password,
                'role' => UserRole::Admin,
            ],
        );
    }
}
