<?php

namespace App\Http\Resources;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class AdminClientDetailResource extends JsonResource
{
    /**
     * Transform detailed customer record with status breakdown and booking history.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        /** @var array{client: User, status_summary: list<array<string, mixed>>} $payload */
        $payload = $this->resource;
        $client = $payload['client'];

        return array_merge(
            (new AdminClientResource($client))->toArray($request),
            [
                'status_summary' => $payload['status_summary'],
                'bookings' => AdminBookingResource::collection($client->bookings),
            ],
        );
    }
}
