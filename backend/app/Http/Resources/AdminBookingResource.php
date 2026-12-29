<?php

namespace App\Http\Resources;

use App\Models\Booking;
use Illuminate\Http\Request;

/**
 * @mixin Booking
 */
class AdminBookingResource extends CustomerBookingResource
{
    /**
     * Extend customer booking view with admin-only fields (internal_note, customer, changer logs).
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return array_merge(parent::toArray($request), [
            'internal_note' => $this->internal_note,
            'customer' => new UserResource($this->whenLoaded('user')),
            'status_logs' => AdminBookingStatusLogResource::collection($this->whenLoaded('statusLogs')),
        ]);
    }
}
