<?php

namespace App\Http\Requests\Api\V1\Admin;

class UpdatePackageRequest extends BasePackageRequest
{
    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'name' => ['sometimes', 'required', 'string', 'min:2', 'max:150'],
            'description' => ['sometimes', 'required', 'string', 'min:5', 'max:3000'],
            'price' => ['sometimes', 'required', $this->positiveIntegerRule('Harga paket')],
            'crew_count' => ['sometimes', 'required', $this->positiveIntegerRule('Jumlah crew')],
            'is_active' => ['sometimes', 'boolean'],
            'image' => array_merge(['sometimes', 'nullable'], $this->imageRules()),
            'features' => ['sometimes', 'required', 'array', 'min:1'],
            'features.*' => ['required', 'string', 'min:2', 'max:255'],
        ];
    }
}
