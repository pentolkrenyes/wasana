<?php

namespace App\Http\Resources;

use App\Models\PackageFeature;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin PackageFeature
 */
class PackageFeatureResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => (int) $this->id,
            'feature_name' => $this->feature_name,
            'sort_order' => (int) $this->sort_order,
        ];
    }
}
