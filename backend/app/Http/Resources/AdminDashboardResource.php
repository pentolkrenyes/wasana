<?php

namespace App\Http\Resources;

use App\Enums\BookingStatus;
use App\Models\Booking;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class AdminDashboardResource extends JsonResource
{
    /**
     * Transform aggregated dashboard summary into a safe API payload without sensitive or fake financial fields.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        /** @var array<string, mixed> $summary */
        $summary = is_array($this->resource) ? $this->resource : [];

        return [
            'statistics' => $summary['statistics'] ?? [],
            'status_summary' => $summary['status_summary'] ?? [],
            'recent_bookings' => collect($summary['recent_bookings'] ?? [])
                ->map(fn (Booking $booking): array => $this->mapRecentBooking($booking))
                ->values()
                ->all(),
            'upcoming_events' => collect($summary['upcoming_events'] ?? [])
                ->map(fn (Booking $booking): array => $this->mapUpcomingEvent($booking))
                ->values()
                ->all(),
        ];
    }

    /**
     * @return array<string, mixed>
     */
    private function mapRecentBooking(Booking $booking): array
    {
        $status = $this->resolveStatus($booking->status);

        return [
            'id' => (int) $booking->id,
            'booking_code' => $booking->booking_code,
            'bride_name' => $booking->bride_name,
            'groom_name' => $booking->groom_name,
            'couple_name' => trim("{$booking->bride_name} & {$booking->groom_name}"),
            'event_date' => $booking->event_date?->format('Y-m-d'),
            'package_name_snapshot' => $booking->package_name_snapshot,
            'package_price_snapshot' => (int) $booking->package_price_snapshot,
            'status' => $status?->value ?? (string) $booking->status,
            'status_label' => $status?->label(),
            'created_at' => $booking->created_at?->toIso8601String(),
        ];
    }

    /**
     * @return array<string, mixed>
     */
    private function mapUpcomingEvent(Booking $booking): array
    {
        $status = $this->resolveStatus($booking->status);

        return [
            'id' => (int) $booking->id,
            'booking_code' => $booking->booking_code,
            'bride_name' => $booking->bride_name,
            'groom_name' => $booking->groom_name,
            'couple_name' => trim("{$booking->bride_name} & {$booking->groom_name}"),
            'event_date' => $booking->event_date?->format('Y-m-d'),
            'event_time' => substr((string) $booking->event_time, 0, 5),
            'venue' => $booking->venue,
            'package_name_snapshot' => $booking->package_name_snapshot,
            'status' => $status?->value ?? (string) $booking->status,
            'status_label' => $status?->label(),
        ];
    }

    private function resolveStatus(mixed $value): ?BookingStatus
    {
        if ($value instanceof BookingStatus) {
            return $value;
        }

        return BookingStatus::tryFrom((string) $value);
    }
}
