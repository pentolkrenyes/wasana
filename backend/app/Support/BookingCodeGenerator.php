<?php

namespace App\Support;

use App\Models\Booking;
use RuntimeException;

class BookingCodeGenerator
{
    private const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

    private const RANDOM_LENGTH = 6;

    private const MAX_ATTEMPTS = 15;

    public static function generate(): string
    {
        $datePart = now('Asia/Jakarta')->format('Ymd');

        for ($attempt = 0; $attempt < self::MAX_ATTEMPTS; $attempt++) {
            $candidate = sprintf('WSN-%s-%s', $datePart, self::randomSegment());

            if (! Booking::where('booking_code', $candidate)->exists()) {
                return $candidate;
            }
        }

        throw new RuntimeException('Gagal menghasilkan kode booking unik.');
    }

    private static function randomSegment(): string
    {
        $maxIndex = strlen(self::ALPHABET) - 1;
        $segment = '';

        for ($i = 0; $i < self::RANDOM_LENGTH; $i++) {
            $segment .= self::ALPHABET[random_int(0, $maxIndex)];
        }

        return $segment;
    }
}
