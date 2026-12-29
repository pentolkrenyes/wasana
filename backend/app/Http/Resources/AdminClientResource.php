<?php

namespace App\Http\Resources;

use App\Enums\BookingStatus;
use App\Models\Booking;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin User
 */
class AdminClientResource extends JsonResource
{
    /**
     * Transform customer account summary safely (never exposes password or tokens).
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $latestBooking = $this->whenLoaded('latestBooking');

        return [
            'id' => (int) $this->id,
            'name' => $this->name,
            'phone' => $this->phone,
            'email' => $this->email,
            'registered_at' => $this->created_at?->toIso8601String(),
            'total_bookings' => (int) ($this->bookings_count ?? 0),
            'latest_booking' => $this->formatLatestBooking($latestBooking instanceof Booking ? $latestBooking : null),
            'latest_booking_at' => $latestBooking instanceof Booking
                ? $latestBooking->created_at?->toIso8601String()
                : null,
        ];
    }

    /**
     * @return array<string, mixed>|null
     */
    protected function formatLatestBooking(?Booking $booking): ?array
    {
        if ($booking === null) {
            return null;
        }

        $status = $booking->status instanceof BookingStatus
            ? $booking->status
            : BookingStatus::tryFrom((string) $booking->status);

        return [
            'id' => (int) $booking->id,
            'booking_code' => $booking->booking_code,
            'event_date' => $booking->event_date?->format('Y-m-d'),
            'package_name_snapshot' => $booking->package_name_snapshot,
            'package_price_snapshot' => (int) $booking->package_price_snapshot,
            'status' => $status?->value ?? (string) $booking->status,
            'status_label' => $status?->label(),
            'created_at' => $booking->created_at?->toIso8601String(),
        ];
    }
}
