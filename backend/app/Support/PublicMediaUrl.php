<?php

namespace App\Support;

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
    public static function resolve(?string $path): ?string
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

        return Storage::disk('public')->url($normalizedPath);
    }
}
