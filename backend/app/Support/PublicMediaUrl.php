<?php

namespace App\Support;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class PublicMediaUrl
{
    public static function isPlaceholder(?string $path): bool
    {
        if ($path === null) {
            return false;
        }

        return str_starts_with(trim($path), 'placeholder://');
    }

    /**
     * Resolve a stored public path or external URL into a client-consumable HTTP(S) URL.
     * Placeholder markers return null so mobile clients render dedicated placeholder UI.
     */
    public static function resolve(?string $path, ?Request $request = null): ?string
    {
        if ($path === null) {
            return null;
        }

        $trimmed = trim($path);
        if ($trimmed === '' || self::isPlaceholder($trimmed)) {
            return null;
        }

        if (str_starts_with($trimmed, 'http://') || str_starts_with($trimmed, 'https://')) {
            return $trimmed;
        }

        $normalizedPath = ltrim($trimmed, '/');
        if (str_starts_with($normalizedPath, 'storage/')) {
            $normalizedPath = substr($normalizedPath, strlen('storage/'));
        }

        $resolvedUrl = Storage::disk('public')->url($normalizedPath);
        $activeRequest = $request ?? (app()->bound('request') ? request() : null);

        if ($activeRequest instanceof Request && self::shouldMatchRequestOrigin($resolvedUrl)) {
            $parsedUrl = parse_url($resolvedUrl);
            $storagePath = is_array($parsedUrl) && isset($parsedUrl['path'])
                ? $parsedUrl['path']
                : '/storage/'.ltrim($normalizedPath, '/');
            $origin = $activeRequest->getSchemeAndHttpHost();

            if ($origin !== '') {
                return $origin.$storagePath;
            }
        }

        return $resolvedUrl;
    }

    private static function shouldMatchRequestOrigin(string $resolvedUrl): bool
    {
        $host = parse_url($resolvedUrl, PHP_URL_HOST);

        return in_array($host, [null, '', 'localhost', '127.0.0.1'], true);
    }
}
