<?php

namespace App\Enums;

enum BookingStatus: string
{
    case Pending = 'pending';
    case Contacted = 'contacted';
    case Negotiation = 'negotiation';
    case WaitingConfirmation = 'waiting_confirmation';
    case Confirmed = 'confirmed';
    case Completed = 'completed';
    case Cancelled = 'cancelled';

    public function label(): string
    {
        return match ($this) {
            self::Pending => 'Menunggu Diproses',
            self::Contacted => 'Sudah Dihubungi',
            self::Negotiation => 'Konsultasi',
            self::WaitingConfirmation => 'Menunggu Konfirmasi',
            self::Confirmed => 'Dikonfirmasi',
            self::Completed => 'Selesai',
            self::Cancelled => 'Dibatalkan',
        };
    }

    public function isTerminal(): bool
    {
        return match ($this) {
            self::Completed, self::Cancelled => true,
            default => false,
        };
    }

    /**
     * @return list<self>
     */
    public function allowedTransitions(): array
    {
        return match ($this) {
            self::Pending => [
                self::Contacted,
                self::Negotiation,
                self::WaitingConfirmation,
                self::Confirmed,
                self::Cancelled,
            ],
            self::Contacted => [
                self::Negotiation,
                self::WaitingConfirmation,
                self::Confirmed,
                self::Cancelled,
            ],
            self::Negotiation => [
                self::WaitingConfirmation,
                self::Confirmed,
                self::Cancelled,
            ],
            self::WaitingConfirmation => [
                self::Confirmed,
                self::Cancelled,
            ],
            self::Confirmed => [
                self::Completed,
                self::Cancelled,
            ],
            self::Completed, self::Cancelled => [],
        };
    }

    public function canTransitionTo(self $next): bool
    {
        return in_array($next, $this->allowedTransitions(), true);
    }
}
