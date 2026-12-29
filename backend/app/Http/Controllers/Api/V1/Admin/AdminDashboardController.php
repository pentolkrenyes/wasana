<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\AdminDashboardResource;
use App\Services\AdminDashboardService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;

class AdminDashboardController extends Controller
{
    public function __construct(private readonly AdminDashboardService $dashboardService) {}

    public function index(): JsonResponse
    {
        $summary = $this->dashboardService->getSummary();

        return ApiResponse::success(
            new AdminDashboardResource($summary),
            'Ringkasan dashboard admin berhasil diambil',
        );
    }
}
