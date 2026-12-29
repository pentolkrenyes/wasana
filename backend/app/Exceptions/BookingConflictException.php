<?php

namespace App\Exceptions;

use RuntimeException;

class BookingConflictException extends RuntimeException
{
    public function __construct(
        string $message = 'Tanggal acara sudah dipesan',
        public readonly string $errorCode = 'BOOKING_DATE_CONFLICT',
    ) {
        parent::__construct($message, 409);
    }
}
