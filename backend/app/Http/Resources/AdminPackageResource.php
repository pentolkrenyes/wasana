<?php

namespace App\Http\Resources;

use App\Models\Package;
use App\Support\PublicMediaUrl;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin Package
 */
class AdminPackageResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => (int) $this->id,
            'name' => $this->name,
            'slug' => $this->slug,
            'description' => $this->description,
            'price' => (int) $this->price,
            'crew_count' => (int) $this->crew_count,
            'image' => $this->image,
            'image_url' => PublicMediaUrl::resolve($this->image, $request),
            'is_placeholder_image' => $this->image === null || PublicMediaUrl::isPlaceholder($this->image),
            'is_active' => (bool) $this->is_active,
            'bookings_count' => $this->whenCounted('bookings', fn (): int => (int) $this->bookings_count),
            'features' => PackageFeatureResource::collection($this->whenLoaded('features')),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
