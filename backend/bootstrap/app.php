<?php

use App\Exceptions\BookingConflictException;
use App\Exceptions\InvalidBookingTransitionException;
use App\Http\Middleware\EnsureUserHasRole;
use App\Support\ApiResponse;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Exceptions\ThrottleRequestsException;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->alias([
            'role' => EnsureUserHasRole::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(
            fn (Request $request) => $request->is('api/*') || $request->expectsJson(),
        );

        $exceptions->render(function (Throwable $e, Request $request) {
            if (! $request->is('api/*')) {
                return null;
            }

            if ($e instanceof ValidationException) {
                return ApiResponse::error(
                    'Data yang dikirim belum valid',
                    $e->status,
                    $e->errors(),
                );
            }

            if ($e instanceof BookingConflictException) {
                return ApiResponse::error($e->getMessage(), 409, null, $e->errorCode);
            }

            if ($e instanceof InvalidBookingTransitionException) {
                return ApiResponse::error(
                    $e->getMessage(),
                    422,
                    $e->errors !== [] ? $e->errors : null,
                );
            }

            if ($e instanceof AuthenticationException) {
                return ApiResponse::error('Silakan login terlebih dahulu', 401);
            }

            if ($e instanceof AuthorizationException) {
                return ApiResponse::error('Anda tidak memiliki akses untuk tindakan ini', 403);
            }

            if ($e instanceof ThrottleRequestsException) {
                return ApiResponse::error(
                    'Terlalu banyak percobaan, silakan coba lagi nanti.',
                    429,
                );
            }

            if ($e instanceof HttpExceptionInterface) {
                $statusCode = $e->getStatusCode();
                $message = match ($statusCode) {
                    400 => 'Permintaan tidak valid',
                    403 => 'Anda tidak memiliki akses untuk tindakan ini',
                    404 => 'Endpoint atau data tidak ditemukan',
                    405 => 'Metode HTTP tidak diizinkan',
                    413 => 'Ukuran data atau file melebihi batas yang diizinkan server',
                    419 => 'Sesi permintaan kedaluwarsa, silakan coba lagi',
                    429 => 'Terlalu banyak percobaan, silakan coba lagi nanti.',
                    503 => 'Layanan sedang dalam pemeliharaan, silakan coba lagi nanti',
                    default => $statusCode >= 500 && ! config('app.debug')
                        ? 'Terjadi kesalahan pada server'
                        : ($e->getMessage() !== '' && config('app.debug')
                            ? $e->getMessage()
                            : 'Permintaan tidak dapat diproses'),
                };

                return ApiResponse::error($message, $statusCode);
            }

            if (! config('app.debug')) {
                return ApiResponse::error('Terjadi kesalahan pada server', 500);
            }

            return null;
        });
    })->create();
