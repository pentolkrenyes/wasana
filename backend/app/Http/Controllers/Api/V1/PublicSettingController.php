<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\PublicSettingResource;
use App\Models\AppSetting;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;

class PublicSettingController extends Controller
{
    public function index(): JsonResponse
    {
        $settings = AppSetting::query()
            ->whereIn('setting_key', PublicSettingResource::ALLOWED_KEYS)
            ->pluck('setting_value', 'setting_key')
            ->all();

        return ApiResponse::success(
            new PublicSettingResource($settings),
            'Informasi aplikasi berhasil diambil',
        );
    }
}
