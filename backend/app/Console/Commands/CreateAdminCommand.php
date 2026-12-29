<?php

namespace App\Console\Commands;

use App\Enums\UserRole;
use App\Models\User;
use App\Support\PhoneNormalizer;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Validator;
use InvalidArgumentException;

class CreateAdminCommand extends Command
{
    protected $signature = 'wasana:create-admin
                            {--name= : Nama lengkap admin}
                            {--phone= : Nomor WhatsApp admin}
                            {--email= : Email admin (opsional)}';

    protected $description = 'Membuat akun admin WASANA secara aman melalui input interaktif tanpa credential hardcoded';

    public function handle(): int
    {
        $name = trim((string) ($this->option('name') ?: $this->ask('Nama lengkap admin')));
        $rawPhone = trim((string) ($this->option('phone') ?: $this->ask('Nomor WhatsApp admin (contoh: 085869757356 atau 6285869757356)')));
        $emailOption = $this->option('email');
        $rawEmail = $emailOption !== null
            ? trim((string) $emailOption)
            : trim((string) $this->ask('Email admin (kosongkan jika tidak menggunakan email)', ''));

        if ($name === '') {
            $this->error('Nama admin wajib diisi.');

            return self::FAILURE;
        }

        try {
            $phone = PhoneNormalizer::normalize($rawPhone);
        } catch (InvalidArgumentException $e) {
            $this->error($e->getMessage());

            return self::FAILURE;
        }

        $email = $rawEmail !== '' ? mb_strtolower($rawEmail) : null;

        if ($email !== null) {
            $validator = Validator::make(['email' => $email], ['email' => ['email']]);
            if ($validator->fails()) {
                $this->error('Format email tidak valid.');

                return self::FAILURE;
            }
        }

        if (User::where('phone', $phone)->exists()) {
            $this->error("Akun dengan nomor WhatsApp {$phone} sudah terdaftar.");

            return self::FAILURE;
        }

        if ($email !== null && User::where('email', $email)->exists()) {
            $this->error("Akun dengan email {$email} sudah terdaftar.");

            return self::FAILURE;
        }

        $password = (string) $this->secret('Password admin (minimal 8 karakter)');
        if (mb_strlen($password) < 8) {
            $this->error('Password admin minimal 8 karakter.');

            return self::FAILURE;
        }

        $confirmation = (string) $this->secret('Konfirmasi password admin');
        if ($password !== $confirmation) {
            $this->error('Konfirmasi password tidak cocok.');

            return self::FAILURE;
        }

        $admin = User::create([
            'name' => $name,
            'phone' => $phone,
            'email' => $email,
            'password' => $password,
            'role' => UserRole::Admin,
        ]);

        $this->info("Akun admin berhasil dibuat (ID: {$admin->id}, WhatsApp: {$admin->phone}).");

        return self::SUCCESS;
    }
}
