<?php

namespace App\Http\Requests\Api\V1\Booking;

use App\Support\PhoneNormalizer;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreBookingRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    protected function prepareForValidation(): void
    {
        $payload = [
            'bride_name' => is_string($this->input('bride_name')) ? trim($this->input('bride_name')) : $this->input('bride_name'),
            'groom_name' => is_string($this->input('groom_name')) ? trim($this->input('groom_name')) : $this->input('groom_name'),
            'phone' => PhoneNormalizer::normalizeForValidation($this->input('phone')),
            'event_type' => is_string($this->input('event_type')) ? trim($this->input('event_type')) : $this->input('event_type'),
            'venue' => is_string($this->input('venue')) ? trim($this->input('venue')) : $this->input('venue'),
            'venue_address' => is_string($this->input('venue_address')) ? trim($this->input('venue_address')) : $this->input('venue_address'),
            'notes' => is_string($this->input('notes')) ? (trim($this->input('notes')) === '' ? null : trim($this->input('notes'))) : $this->input('notes'),
        ];

        if ($this->headers->has('Idempotency-Key')) {
            $payload['idempotency_key'] = trim((string) $this->header('Idempotency-Key'));
        }

        $this->merge($payload);
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        $todayJakarta = now('Asia/Jakarta')->toDateString();

        return [
            'package_id' => [
                'required',
                'integer',
                Rule::exists('packages', 'id')
                    ->where('is_active', true)
                    ->whereNull('deleted_at'),
            ],
            'bride_name' => ['required', 'string', 'min:2', 'max:120'],
            'groom_name' => ['required', 'string', 'min:2', 'max:120'],
            'phone' => ['required', 'string', 'regex:/^628[0-9]{7,13}$/'],
            'event_type' => ['required', 'string', 'min:2', 'max:100'],
            'event_date' => ['required', 'date_format:Y-m-d', 'after_or_equal:'.$todayJakarta],
            'event_time' => ['required', 'string', 'regex:/^(?:[01]\d|2[0-3]):[0-5]\d(?::[0-5]\d)?$/'],
            'venue' => ['required', 'string', 'min:2', 'max:255'],
            'venue_address' => ['required', 'string', 'min:5', 'max:1000'],
            'notes' => ['nullable', 'string', 'max:2000'],
            'idempotency_key' => ['sometimes', 'required', 'string', 'max:64'],

            // Client tampering protection: forbidden fields.
            'booking_code' => ['prohibited'],
            'status' => ['prohibited'],
            'price' => ['prohibited'],
            'package_price_snapshot' => ['prohibited'],
            'package_name_snapshot' => ['prohibited'],
            'package_features_snapshot' => ['prohibited'],
            'user_id' => ['prohibited'],
            'internal_note' => ['prohibited'],
            'confirmed_event_date' => ['prohibited'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'package_id.required' => 'Paket wajib dipilih.',
            'package_id.integer' => 'Paket tidak valid.',
            'package_id.exists' => 'Paket tidak tersedia atau sedang nonaktif.',
            'bride_name.required' => 'Nama calon pengantin wanita wajib diisi.',
            'groom_name.required' => 'Nama calon pengantin pria wajib diisi.',
            'phone.required' => 'Nomor WhatsApp wajib diisi.',
            'phone.regex' => 'Format nomor WhatsApp tidak valid.',
            'event_type.required' => 'Jenis acara wajib diisi.',
            'event_date.required' => 'Tanggal acara wajib diisi.',
            'event_date.date_format' => 'Format tanggal acara harus YYYY-MM-DD.',
            'event_date.after_or_equal' => 'Tanggal acara tidak boleh di masa lalu.',
            'event_time.required' => 'Jam acara wajib diisi.',
            'event_time.regex' => 'Format jam acara harus HH:MM.',
            'venue.required' => 'Lokasi/venue acara wajib diisi.',
            'venue_address.required' => 'Alamat lengkap lokasi acara wajib diisi.',
            'idempotency_key.required' => 'Header Idempotency-Key tidak boleh kosong.',
            'idempotency_key.max' => 'Header Idempotency-Key maksimal 64 karakter.',
            'booking_code.prohibited' => 'Kode booking dibuat otomatis oleh sistem.',
            'status.prohibited' => 'Status awal booking ditentukan oleh sistem.',
            'price.prohibited' => 'Harga ditentukan oleh paket dari sistem.',
            'package_price_snapshot.prohibited' => 'Harga snapshot ditentukan oleh sistem.',
            'user_id.prohibited' => 'Pemilik booking ditentukan dari akun yang login.',
            'internal_note.prohibited' => 'Catatan internal hanya dapat dikelola admin.',
        ];
    }
}
