<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\ProfileController;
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

    Route::post('/register', [AuthController::class, 'register'])
        ->middleware('throttle:register');
    Route::post('/login', [AuthController::class, 'login'])
        ->middleware('throttle:login');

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

    Route::prefix('admin')
        ->middleware(['auth:sanctum', 'role:admin'])
        ->group(function (): void {
            Route::get('/auth-check', [AuthController::class, 'adminAuthCheck']);
        });
});
