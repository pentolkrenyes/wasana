<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\PackageResource;
use App\Models\Package;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;

class PackageController extends Controller
{
    public function index(): JsonResponse
    {
        $packages = Package::query()
            ->active()
            ->with('features')
            ->orderBy('price')
            ->orderBy('id')
            ->get();

        return ApiResponse::success(
            PackageResource::collection($packages),
            'Data paket berhasil diambil',
        );
    }

    public function show(string $id): JsonResponse
    {
        if (! ctype_digit($id)) {
            return ApiResponse::error('Paket tidak ditemukan', 404);
        }

        $package = Package::query()
            ->active()
            ->with('features')
            ->find((int) $id);

        if (! $package) {
            return ApiResponse::error('Paket tidak ditemukan', 404);
        }

        return ApiResponse::success(
            new PackageResource($package),
            'Detail paket berhasil diambil',
        );
    }
}
