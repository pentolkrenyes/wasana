<?php

namespace App\Http\Requests\Api\V1\Admin;

class StorePackageRequest extends BasePackageRequest
{
    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'min:2', 'max:150'],
            'description' => ['required', 'string', 'min:5', 'max:3000'],
            'price' => ['required', $this->positiveIntegerRule('Harga paket')],
            'crew_count' => ['required', $this->positiveIntegerRule('Jumlah crew')],
            'is_active' => ['sometimes', 'boolean'],
            'image' => array_merge(['nullable'], $this->imageRules()),
            'features' => ['required', 'array', 'min:1'],
            'features.*' => ['required', 'string', 'min:2', 'max:255'],
        ];
    }
}
