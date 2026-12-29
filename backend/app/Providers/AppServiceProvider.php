<?php

namespace App\Providers;

use App\Support\PhoneNormalizer;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        RateLimiter::for('login', function (Request $request): array {
            $rawIdentifier = (string) $request->input('identifier', '');
            $normalized = PhoneNormalizer::tryNormalize($rawIdentifier)
                ?? mb_strtolower(trim($rawIdentifier));

            return [
                Limit::perMinute(5)->by($normalized.'|'.$request->ip()),
                Limit::perMinute(20)->by($request->ip()),
            ];
        });

        RateLimiter::for('register', function (Request $request): Limit {
            return Limit::perMinute(5)->by($request->ip());
        });

        RateLimiter::for('change-password', function (Request $request): Limit {
            return Limit::perMinute(5)->by((string) ($request->user()?->id ?: $request->ip()));
        });
    }
}
