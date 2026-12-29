<?php

namespace Database\Seeders;

use App\Models\Package;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class PackageSeeder extends Seeder
{
    public function run(): void
    {
        $packages = [
            [
                'name' => 'Paket Aruna',
                'slug' => 'paket-aruna',
                'description' => 'Paket wedding organizer inti untuk akad maupun resepsi yang tertib, hangat, dan terkoordinasi rapi.',
                'price' => 1500000,
                'crew_count' => 4,
                'image' => null,
                'is_active' => true,
                'features' => [
                    'MC (Master of Ceremony)',
                    'Qori',
                    'Wedding Content Creator (WCC)',
                    'Wedding Planner',
                    '1 kali meeting dengan klien',
                    'Tim hadir 1 jam sebelum acara',
                    'Pengecekan loading dan kesiapan acara',
                    'Koordinasi dan konfirmasi vendor',
                    'Durasi kerja 6–7 jam',
                    'Konsultasi dan pendampingan gratis',
                ],
            ],
            [
                'name' => 'Paket Maheswara',
                'slug' => 'paket-maheswara',
                'description' => 'Paket wedding organizer dengan tambahan kapasitas crew untuk kelancaran koordinasi acara skala menengah.',
                'price' => 2000000,
                'crew_count' => 5,
                'image' => null,
                'is_active' => true,
                'features' => [
                    'MC (Master of Ceremony)',
                    'Qori',
                    'Wedding Content Creator (WCC)',
                    'Wedding Planner',
                    '1 kali meeting dengan klien',
                    'Tim hadir 1 jam sebelum acara',
                    'Pengecekan loading dan kesiapan acara',
                    'Koordinasi dan konfirmasi vendor',
                    'Durasi kerja 6–7 jam',
                    'Konsultasi dan pendampingan gratis',
                ],
            ],
            [
                'name' => 'Paket Paramita',
                'slug' => 'paket-paramita',
                'description' => 'Paket lengkap dengan pendampingan persiapan 1 bulan, koordinasi vendor menyeluruh, serta properti selebrasi.',
                'price' => 2500000,
                'crew_count' => 6,
                'image' => null,
                'is_active' => true,
                'features' => [
                    'MC (Master of Ceremony)',
                    'Qori',
                    'Wedding Content Creator (WCC)',
                    'Wedding Planner',
                    'Pendampingan persiapan selama 1 bulan',
                    'Meeting dan koordinasi dengan vendor',
                    'Pelepasan balon',
                    'Gratis bubble guns',
                    'Tim hadir 1 jam sebelum acara',
                    'Koordinasi dan konfirmasi vendor',
                    'Durasi kerja 6–7 jam',
                    'Konsultasi dan pendampingan gratis',
                ],
            ],
        ];

        DB::transaction(function () use ($packages): void {
            foreach ($packages as $packageData) {
                $features = $packageData['features'];
                unset($packageData['features']);

                $package = Package::withTrashed()->updateOrCreate(
                    ['slug' => $packageData['slug']],
                    array_merge($packageData, ['deleted_at' => null]),
                );

                $package->features()->delete();

                foreach ($features as $index => $featureName) {
                    $package->features()->create([
                        'feature_name' => $featureName,
                        'sort_order' => $index + 1,
                    ]);
                }
            }
        });
    }
}
