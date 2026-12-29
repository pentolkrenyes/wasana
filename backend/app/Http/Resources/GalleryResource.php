<?php

namespace App\Http\Resources;

use App\Models\Gallery;
use App\Support\PublicMediaUrl;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin Gallery
 */
class GalleryResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $isPlaceholder = PublicMediaUrl::isPlaceholder($this->image);

        return [
            'id' => (int) $this->id,
            'title' => $this->title,
            'description' => $this->description,
            'category' => $this->category,
            'image_url' => PublicMediaUrl::resolve($this->image, $request),
            'is_placeholder' => $isPlaceholder,
            'placeholder_note' => $isPlaceholder
                ? 'Gambar placeholder: dokumentasi acara resmi WASANA belum diunggah.'
                : null,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
