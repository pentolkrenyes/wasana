<?php

namespace App\Services;

use App\Enums\BookingStatus;
use App\Exceptions\BookingConflictException;
use App\Exceptions\InvalidBookingTransitionException;
use App\Models\Booking;
use App\Models\BookingStatusLog;
use App\Models\Package;
use App\Models\User;
use App\Support\BookingCodeGenerator;
use App\Support\PhoneNormalizer;
use Illuminate\Database\QueryException;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class BookingService
{
    /**
     * Create a customer booking inside a database transaction with snapshot & idempotency protection.
     *
     * @param  array<string, mixed>  $validated
     * @return array{booking: Booking, created: bool}
     */
    public function createCustomerBooking(User $customer, array $validated, ?string $idempotencyKey = null): array
    {
        $normalizedKey = $idempotencyKey !== null && trim($idempotencyKey) !== ''
            ? trim($idempotencyKey)
            : null;

        $normalizedPayload = [
            'package_id' => (int) $validated['package_id'],
            'bride_name' => trim((string) $validated['bride_name']),
            'groom_name' => trim((string) $validated['groom_name']),
            'phone' => PhoneNormalizer::normalize((string) $validated['phone']),
            'event_type' => trim((string) $validated['event_type']),
            'event_date' => (string) $validated['event_date'],
            'event_time' => $this->normalizeTime((string) $validated['event_time']),
            'venue' => trim((string) $validated['venue']),
            'venue_address' => trim((string) $validated['venue_address']),
            'notes' => isset($validated['notes']) && trim((string) $validated['notes']) !== ''
                ? trim((string) $validated['notes'])
                : null,
        ];

        $payloadHash = hash('sha256', json_encode($normalizedPayload, JSON_THROW_ON_ERROR));

        $maxRetries = 3;
        for ($attempt = 1; $attempt <= $maxRetries; $attempt++) {
            try {
                return DB::transaction(function () use ($customer, $normalizedKey, $payloadHash, $normalizedPayload): array {
                    if ($normalizedKey !== null) {
                        $existing = Booking::query()
                            ->where('user_id', $customer->id)
                            ->where('idempotency_key', $normalizedKey)
                            ->lockForUpdate()
                            ->first();

                        if ($existing !== null) {
                            return $this->resolveIdempotentReplay($existing, $payloadHash);
                        }
                    }

                    $package = Package::query()
                        ->active()
                        ->with('features')
                        ->find($normalizedPayload['package_id']);

                    if (! $package) {
                        throw ValidationException::withMessages([
                            'package_id' => ['Paket yang dipilih tidak tersedia atau sedang nonaktif.'],
                        ]);
                    }

                    $booking = Booking::create(array_merge(
                        [
                            'booking_code' => BookingCodeGenerator::generate(),
                            'idempotency_key' => $normalizedKey,
                            'idempotency_hash' => $normalizedKey !== null ? $payloadHash : null,
                            'user_id' => $customer->id,
                            'package_id' => $package->id,
                            'bride_name' => $normalizedPayload['bride_name'],
                            'groom_name' => $normalizedPayload['groom_name'],
                            'phone' => $normalizedPayload['phone'],
                            'event_type' => $normalizedPayload['event_type'],
                            'event_date' => $normalizedPayload['event_date'],
                            'event_time' => $normalizedPayload['event_time'],
                            'venue' => $normalizedPayload['venue'],
                            'venue_address' => $normalizedPayload['venue_address'],
                            'notes' => $normalizedPayload['notes'],
                            'internal_note' => null,
                            'status' => BookingStatus::Pending,
                        ],
                        Booking::buildPackageSnapshot($package),
                    ));

                    BookingStatusLog::create([
                        'booking_id' => $booking->id,
                        'changed_by' => $customer->id,
                        'old_status' => null,
                        'new_status' => BookingStatus::Pending,
                        'note' => 'Booking baru dibuat oleh customer',
                    ]);

                    return [
                        'booking' => $booking->load(['statusLogs', 'package.features']),
                        'created' => true,
                    ];
                });
            } catch (QueryException $e) {
                if (! $this->isUniqueConstraintViolation($e)) {
                    throw $e;
                }

                if ($normalizedKey !== null) {
                    $existing = Booking::query()
                        ->where('user_id', $customer->id)
                        ->where('idempotency_key', $normalizedKey)
                        ->first();

                    if ($existing !== null) {
                        return $this->resolveIdempotentReplay($existing, $payloadHash);
                    }
                }

                if ($attempt === $maxRetries) {
                    throw $e;
                }
            }
        }

        throw new \RuntimeException('Gagal membuat booking.');
    }

    /**
     * Update booking status by admin with enum transition guard, date locking, and status logging.
     */
    public function updateStatusByAdmin(
        Booking $booking,
        User $admin,
        BookingStatus $targetStatus,
        ?string $note = null,
        bool $hasInternalNote = false,
        ?string $internalNote = null,
    ): Booking {
        $eventDate = $booking->event_date->format('Y-m-d');
        $cleanNote = $note !== null && trim($note) !== '' ? trim($note) : null;

        return $this->withDateLock($eventDate, $targetStatus === BookingStatus::Confirmed, function () use (
            $booking,
            $admin,
            $targetStatus,
            $cleanNote,
            $hasInternalNote,
            $internalNote,
            $eventDate,
        ): Booking {
            try {
                return DB::transaction(function () use (
                    $booking,
                    $admin,
                    $targetStatus,
                    $cleanNote,
                    $hasInternalNote,
                    $internalNote,
                    $eventDate,
                ): Booking {
                    if ($targetStatus === BookingStatus::Confirmed) {
                        // Lock all rows for this event date in deterministic ID order first to avoid deadlocks.
                        $dateBookings = Booking::query()
                            ->whereDate('event_date', $eventDate)
                            ->orderBy('id')
                            ->lockForUpdate()
                            ->get();

                        $lockedBooking = $dateBookings->firstWhere('id', $booking->id)
                            ?? Booking::query()->whereKey($booking->id)->lockForUpdate()->firstOrFail();

                        $this->assertTransitionAllowed($lockedBooking->status, $targetStatus, $cleanNote);

                        $hasConflict = $dateBookings->contains(
                            fn (Booking $item): bool => $item->id !== $lockedBooking->id
                                && $item->status === BookingStatus::Confirmed,
                        );

                        if ($hasConflict) {
                            throw new BookingConflictException('Tanggal acara sudah dipesan', 'BOOKING_DATE_CONFLICT');
                        }
                    } else {
                        $lockedBooking = Booking::query()
                            ->whereKey($booking->id)
                            ->lockForUpdate()
                            ->firstOrFail();

                        $this->assertTransitionAllowed($lockedBooking->status, $targetStatus, $cleanNote);
                    }

                    $oldStatus = $lockedBooking->status;
                    $lockedBooking->status = $targetStatus;

                    if ($hasInternalNote) {
                        $lockedBooking->internal_note = $internalNote !== null && trim($internalNote) !== ''
                            ? trim($internalNote)
                            : null;
                    }

                    $lockedBooking->save();

                    BookingStatusLog::create([
                        'booking_id' => $lockedBooking->id,
                        'changed_by' => $admin->id,
                        'old_status' => $oldStatus,
                        'new_status' => $targetStatus,
                        'note' => $cleanNote,
                    ]);

                    return $lockedBooking->fresh(['user', 'package.features', 'statusLogs.changer']);
                });
            } catch (QueryException $e) {
                if ($targetStatus === BookingStatus::Confirmed && $this->isUniqueConstraintViolation($e)) {
                    throw new BookingConflictException('Tanggal acara sudah dipesan', 'BOOKING_DATE_CONFLICT');
                }

                throw $e;
            }
        });
    }

    /**
     * @return array{booking: Booking, created: bool}
     */
    private function resolveIdempotentReplay(Booking $existing, string $payloadHash): array
    {
        if (! hash_equals((string) $existing->idempotency_hash, $payloadHash)) {
            throw new BookingConflictException(
                'Idempotency-Key sudah digunakan dengan payload booking yang berbeda',
                'IDEMPOTENCY_CONFLICT',
            );
        }

        return [
            'booking' => $existing->load(['statusLogs', 'package.features']),
            'created' => false,
        ];
    }

    private function assertTransitionAllowed(BookingStatus $current, BookingStatus $target, ?string $note): void
    {
        if (! $current->canTransitionTo($target)) {
            $message = "Transisi status dari {$current->value} ke {$target->value} tidak diizinkan.";

            throw new InvalidBookingTransitionException($message, [
                'status' => [$message],
            ]);
        }

        if ($current === BookingStatus::Confirmed && $target === BookingStatus::Cancelled && $note === null) {
            $message = 'Catatan alasan wajib diisi saat membatalkan booking yang sudah dikonfirmasi.';

            throw new InvalidBookingTransitionException($message, [
                'note' => [$message],
            ]);
        }
    }

    /**
     * Coordinate a per-date mutex on MySQL when confirming to prevent InnoDB gap-lock deadlocks.
     *
     * @template T
     *
     * @param  callable(): T  $callback
     * @return T
     */
    private function withDateLock(string $eventDate, bool $acquireLock, callable $callback): mixed
    {
        if (! $acquireLock || DB::getDriverName() !== 'mysql') {
            return $callback();
        }

        $lockName = 'wasana_booking_confirm_'.$eventDate;
        $result = DB::selectOne('SELECT GET_LOCK(?, 5) AS acquired', [$lockName]);

        if ((int) ($result->acquired ?? 0) !== 1) {
            throw new BookingConflictException('Sedang memproses konfirmasi tanggal yang sama, silakan coba lagi.', 'BOOKING_DATE_LOCK_TIMEOUT');
        }

        try {
            return $callback();
        } finally {
            DB::selectOne('SELECT RELEASE_LOCK(?) AS released', [$lockName]);
        }
    }

    private function normalizeTime(string $time): string
    {
        return Carbon::parse($time)->format('H:i:s');
    }

    private function isUniqueConstraintViolation(QueryException $e): bool
    {
        $sqlState = (string) ($e->errorInfo[0] ?? $e->getCode());
        $driverCode = (int) ($e->errorInfo[1] ?? 0);

        return $sqlState === '23000' || in_array($driverCode, [1062, 19, 2067], true);
    }
}
