<?php

namespace Database\Seeders;

use App\Models\Gallery;
use Illuminate\Database\Seeder;

class GallerySeeder extends Seeder
{
    public function run(): void
    {
        // Menggunakan placeholder berlabel jelas sampai aset foto resmi WASANA tersedia.
        $items = [
            [
                'title' => '[Placeholder] Momen Akad Nikah',
                'description' => 'Contoh dokumentasi suasana akad nikah yang khidmat (placeholder aset resmi).',
                'category' => 'Akad',
                'image' => 'placeholder://wasana/gallery-akad',
                'is_active' => true,
            ],
            [
                'title' => '[Placeholder] Resepsi Elegan',
                'description' => 'Contoh dokumentasi koordinasi acara resepsi pernikahan (placeholder aset resmi).',
                'category' => 'Resepsi',
                'image' => 'placeholder://wasana/gallery-resepsi',
                'is_active' => true,
            ],
            [
                'title' => '[Placeholder] Selebrasi Pelepasan Balon',
                'description' => 'Contoh momen selebrasi bersama pengantin dan tamu (placeholder aset resmi).',
                'category' => 'Selebrasi',
                'image' => 'placeholder://wasana/gallery-selebrasi',
                'is_active' => true,
            ],
        ];

        foreach ($items as $item) {
            Gallery::updateOrCreate(
                ['image' => $item['image']],
                $item,
            );
        }
    }
}
