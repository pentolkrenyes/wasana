<?php

namespace App\Http\Requests\Api\V1\Admin;

use Illuminate\Foundation\Http\FormRequest;

class AdminPackageIndexRequest extends FormRequest
{
    public const DEFAULT_PER_PAGE = 15;

    public const MAX_PER_PAGE = 50;

    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    protected function prepareForValidation(): void
    {
        $payload = [];

        $search = $this->query('search');
        if (is_string($search)) {
            $trimmed = trim($search);
            $payload['search'] = $trimmed === '' ? null : $trimmed;
        }

        if ($this->query->has('is_active')) {
            $raw = $this->query('is_active');
            if ($raw === 'true' || $raw === '1') {
                $payload['is_active'] = true;
            } elseif ($raw === 'false' || $raw === '0') {
                $payload['is_active'] = false;
            }
        }

        if ($payload !== []) {
            $this->merge($payload);
        }
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'search' => ['nullable', 'string', 'max:100'],
            'is_active' => ['nullable', 'boolean'],
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:'.self::MAX_PER_PAGE],
        ];
    }
}
