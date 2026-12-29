<?php

namespace App\Http\Resources;

use App\Models\BookingStatusLog;
use Illuminate\Http\Request;

/**
 * @mixin BookingStatusLog
 */
class AdminBookingStatusLogResource extends BookingStatusLogResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return array_merge(parent::toArray($request), [
            'changed_by' => $this->whenLoaded('changer', function (): ?array {
                if ($this->changer === null) {
                    return null;
                }

                return [
                    'id' => (int) $this->changer->id,
                    'name' => $this->changer->name,
                    'role' => $this->changer->role->value,
                ];
            }),
        ]);
    }
}
