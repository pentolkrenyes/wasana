<?php

namespace App\Support;

use InvalidArgumentException;

class PhoneNormalizer
{
    /**
     * Normalize Indonesian phone/WhatsApp numbers to canonical `628...` digits.
     */
    public static function normalize(string $rawPhone): string
    {
        $digits = preg_replace('/\D+/', '', trim($rawPhone)) ?? '';

        if ($digits === '') {
            throw new InvalidArgumentException('Nomor WhatsApp wajib diisi.');
        }

        if (str_starts_with($digits, '620')) {
            $digits = '62'.substr($digits, 3);
        } elseif (str_starts_with($digits, '0')) {
            $digits = '62'.substr($digits, 1);
        } elseif (str_starts_with($digits, '8')) {
            $digits = '62'.$digits;
        }

        if (! self::isValidNormalized($digits)) {
            throw new InvalidArgumentException('Format nomor WhatsApp tidak valid.');
        }

        return $digits;
    }

    public static function tryNormalize(?string $rawPhone): ?string
    {
        if ($rawPhone === null || trim($rawPhone) === '') {
            return null;
        }

        try {
            return self::normalize($rawPhone);
        } catch (InvalidArgumentException) {
            return null;
        }
    }

    public static function isValidNormalized(string $normalizedPhone): bool
    {
        return preg_match('/^628[0-9]{7,13}$/', $normalizedPhone) === 1;
    }
}
