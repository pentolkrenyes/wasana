<?php

namespace App\Http\Resources;

use App\Enums\BookingStatus;
use App\Models\Booking;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin Booking
 */
class CustomerBookingResource extends JsonResource
{
    /**
     * Transform booking safely for customers (never exposes internal_note or idempotency keys).
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $status = $this->status instanceof BookingStatus
            ? $this->status
            : BookingStatus::tryFrom((string) $this->status);

        return [
            'id' => (int) $this->id,
            'booking_code' => $this->booking_code,
            'status' => $status?->value ?? (string) $this->status,
            'status_label' => $status?->label(),
            'bride_name' => $this->bride_name,
            'groom_name' => $this->groom_name,
            'phone' => $this->phone,
            'whatsapp_url' => 'https://wa.me/'.$this->phone,
            'event_type' => $this->event_type,
            'event_date' => $this->event_date?->format('Y-m-d'),
            'event_time' => substr((string) $this->event_time, 0, 5),
            'venue' => $this->venue,
            'venue_address' => $this->venue_address,
            'notes' => $this->notes,
            'package_id' => (int) $this->package_id,
            'package_name_snapshot' => $this->package_name_snapshot,
            'package_price_snapshot' => (int) $this->package_price_snapshot,
            'package_features_snapshot' => array_values($this->package_features_snapshot ?? []),
            'status_logs' => BookingStatusLogResource::collection($this->whenLoaded('statusLogs')),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
