<?php

use App\Http\Controllers\Api\V1\Admin\AdminBookingController;
use App\Http\Controllers\Api\V1\Admin\AdminClientController;
use App\Http\Controllers\Api\V1\Admin\AdminDashboardController;
use App\Http\Controllers\Api\V1\Admin\AdminPackageController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\CustomerBookingController;
use App\Http\Controllers\Api\V1\GalleryController;
use App\Http\Controllers\Api\V1\PackageController;
use App\Http\Controllers\Api\V1\ProfileController;
use App\Http\Controllers\Api\V1\PublicSettingController;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function (): void {
    Route::get('/health', function (): JsonResponse {
        return ApiResponse::success([
            'service' => config('app.name'),
            'status' => 'ok',
            'timezone' => config('app.timezone'),
            'timestamp' => now()->toIso8601String(),
        ], 'WASANA API berjalan normal');
    });

    // Public endpoints
    Route::get('/settings', [PublicSettingController::class, 'index']);
    Route::get('/packages', [PackageController::class, 'index']);
    Route::get('/packages/{id}', [PackageController::class, 'show']);
    Route::get('/gallery', [GalleryController::class, 'index']);

    // Authentication (public with rate limiting)
    Route::post('/register', [AuthController::class, 'register'])
        ->middleware('throttle:register');
    Route::post('/login', [AuthController::class, 'login'])
        ->middleware('throttle:login');

    // Authenticated endpoints (customer & admin)
    Route::middleware(['auth:sanctum', 'role:admin,customer'])->group(function (): void {
        Route::post('/logout', [AuthController::class, 'logout']);
        Route::post('/logout-all', [AuthController::class, 'logoutAll']);

        Route::get('/profile', [ProfileController::class, 'show']);
        Route::put('/profile', [ProfileController::class, 'update']);

        Route::post('/change-password', [ProfileController::class, 'changePassword'])
            ->middleware('throttle:change-password');
        Route::put('/profile/password', [ProfileController::class, 'changePassword'])
            ->middleware('throttle:change-password');
    });

    // Customer booking endpoints
    Route::middleware(['auth:sanctum', 'role:customer'])->group(function (): void {
        Route::post('/bookings', [CustomerBookingController::class, 'store']);
        Route::get('/my-bookings', [CustomerBookingController::class, 'index']);
        Route::get('/my-bookings/{id}', [CustomerBookingController::class, 'show']);
    });

    // Admin-only endpoints
    Route::prefix('admin')
        ->middleware(['auth:sanctum', 'role:admin'])
        ->group(function (): void {
            Route::get('/auth-check', [AuthController::class, 'adminAuthCheck']);
            Route::get('/dashboard', [AdminDashboardController::class, 'index']);

            Route::get('/bookings', [AdminBookingController::class, 'index']);
            Route::get('/bookings/{id}', [AdminBookingController::class, 'show']);
            Route::patch('/bookings/{id}/status', [AdminBookingController::class, 'updateStatus']);

            Route::get('/packages', [AdminPackageController::class, 'index']);
            Route::post('/packages', [AdminPackageController::class, 'store']);
            Route::get('/packages/{id}', [AdminPackageController::class, 'show']);
            Route::put('/packages/{id}', [AdminPackageController::class, 'update']);
            Route::patch('/packages/{id}', [AdminPackageController::class, 'update']);
            Route::delete('/packages/{id}', [AdminPackageController::class, 'destroy']);

            Route::get('/clients', [AdminClientController::class, 'index']);
            Route::get('/clients/{id}', [AdminClientController::class, 'show']);
        });
});
