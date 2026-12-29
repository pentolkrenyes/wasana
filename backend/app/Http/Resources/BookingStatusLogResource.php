<?php

namespace App\Http\Resources;

use App\Enums\BookingStatus;
use App\Models\BookingStatusLog;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin BookingStatusLog
 */
class BookingStatusLogResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $oldStatus = $this->resolveStatus($this->old_status);
        $newStatus = $this->resolveStatus($this->new_status);

        return [
            'id' => (int) $this->id,
            'old_status' => $oldStatus?->value,
            'old_status_label' => $oldStatus?->label(),
            'new_status' => $newStatus?->value ?? (string) $this->new_status,
            'new_status_label' => $newStatus?->label(),
            'note' => $this->note,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }

    private function resolveStatus(mixed $value): ?BookingStatus
    {
        if ($value === null) {
            return null;
        }

        if ($value instanceof BookingStatus) {
            return $value;
        }

        return BookingStatus::tryFrom((string) $value);
    }
}
