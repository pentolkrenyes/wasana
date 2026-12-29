<?php

namespace Database\Seeders;

use App\Models\AppSetting;
use Illuminate\Database\Seeder;

class AppSettingSeeder extends Seeder
{
    public function run(): void
    {
        $settings = [
            'business_name' => config('wasana.business_name'),
            'tagline' => config('wasana.tagline'),
            'whatsapp_display' => config('wasana.whatsapp_display'),
            'whatsapp_number' => config('wasana.whatsapp_number'),
            'instagram' => '',
            'tiktok' => '',
            'operational_timezone' => config('app.timezone', 'Asia/Jakarta'),
        ];

        foreach ($settings as $key => $value) {
            AppSetting::updateOrCreate(
                ['setting_key' => $key],
                ['setting_value' => $value],
            );
        }
    }
}
