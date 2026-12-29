<?php

namespace App\Http\Requests\Api\V1\Admin;

use Closure;
use Illuminate\Foundation\Http\FormRequest;

abstract class BasePackageRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    protected function prepareForValidation(): void
    {
        $payload = [];

        if ($this->has('name') && is_string($this->input('name'))) {
            $payload['name'] = trim($this->input('name'));
        }

        if ($this->has('description') && is_string($this->input('description'))) {
            $payload['description'] = trim($this->input('description'));
        }

        if ($this->has('is_active')) {
            $rawActive = $this->input('is_active');
            if (is_string($rawActive)) {
                $lower = mb_strtolower(trim($rawActive));
                if (in_array($lower, ['true', '1'], true)) {
                    $payload['is_active'] = true;
                } elseif (in_array($lower, ['false', '0'], true)) {
                    $payload['is_active'] = false;
                }
            }
        }

        if ($this->has('features') && is_array($this->input('features'))) {
            $payload['features'] = array_map(
                fn (mixed $item): mixed => is_string($item) ? trim($item) : $item,
                $this->input('features'),
            );
        }

        if ($payload !== []) {
            $this->merge($payload);
        }
    }

    /**
     * @return list<mixed>
     */
    protected function imageRules(): array
    {
        if ($this->hasFile('image')) {
            return [
                'file',
                'image',
                'mimes:jpeg,jpg,png,webp',
                'mimetypes:image/jpeg,image/png,image/webp',
                'max:5120',
            ];
        }

        return ['nullable', 'string', 'max:255'];
    }

    protected function positiveIntegerRule(string $fieldLabel): Closure
    {
        return function (string $attribute, mixed $value, Closure $fail) use ($fieldLabel): void {
            if (is_bool($value) || is_float($value) || is_array($value) || is_object($value)) {
                $fail("{$fieldLabel} harus berupa bilangan bulat positif.");

                return;
            }

            if (is_string($value) && preg_match('/^\d+$/', $value) !== 1) {
                $fail("{$fieldLabel} harus berupa bilangan bulat positif.");

                return;
            }

            if ((int) $value < 1) {
                $fail("{$fieldLabel} minimal 1.");
            }
        };
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'name.required' => 'Nama paket wajib diisi.',
            'name.min' => 'Nama paket minimal 2 karakter.',
            'description.required' => 'Deskripsi paket wajib diisi.',
            'price.required' => 'Harga paket wajib diisi.',
            'crew_count.required' => 'Jumlah crew wajib diisi.',
            'features.required' => 'Fasilitas paket wajib diisi.',
            'features.array' => 'Fasilitas paket harus berupa array.',
            'features.min' => 'Minimal harus ada 1 fasilitas paket.',
            'features.*.required' => 'Setiap item fasilitas wajib diisi.',
            'features.*.string' => 'Setiap item fasilitas harus berupa teks.',
            'is_active.boolean' => 'Status aktif paket harus berupa boolean.',
            'image.image' => 'File harus berupa gambar yang valid.',
            'image.mimes' => 'Format gambar harus JPEG, PNG, atau WebP.',
            'image.mimetypes' => 'MIME type gambar harus JPEG, PNG, atau WebP.',
            'image.max' => 'Ukuran gambar maksimal 5 MB.',
        ];
    }
}
