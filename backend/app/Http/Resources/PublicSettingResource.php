<?php

namespace App\Http\Resources;

use App\Support\PublicMediaUrl;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PublicSettingResource extends JsonResource
{
    /**
     * Explicit allowlist of public-safe app_settings keys.
     *
     * @var list<string>
     */
    public const ALLOWED_KEYS = [
        'business_name',
        'tagline',
        'description',
        'logo',
        'whatsapp_display',
        'whatsapp_number',
        'instagram',
        'tiktok',
        'contact_email',
        'contact_address',
        'operational_hours',
        'operational_timezone',
    ];

    /**
     * Transform only whitelisted public settings into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        /** @var array<string, ?string> $settings */
        $settings = is_array($this->resource) ? $this->resource : [];

        $whatsappNumber = $this->cleanValue($settings['whatsapp_number'] ?? null);
        $logoRaw = $this->cleanValue($settings['logo'] ?? null);

        return [
            'business_name' => $this->cleanValue($settings['business_name'] ?? null),
            'tagline' => $this->cleanValue($settings['tagline'] ?? null),
            'description' => $this->cleanValue($settings['description'] ?? null),
            'logo_url' => PublicMediaUrl::resolve($logoRaw, $request),
            'is_logo_placeholder' => $logoRaw === null || PublicMediaUrl::isPlaceholder($logoRaw),
            'whatsapp_display' => $this->cleanValue($settings['whatsapp_display'] ?? null),
            'whatsapp_number' => $whatsappNumber,
            'whatsapp_url' => $whatsappNumber !== null ? 'https://wa.me/'.$whatsappNumber : null,
            'instagram' => $this->cleanValue($settings['instagram'] ?? null),
            'tiktok' => $this->cleanValue($settings['tiktok'] ?? null),
            'contact_email' => $this->cleanValue($settings['contact_email'] ?? null),
            'contact_address' => $this->cleanValue($settings['contact_address'] ?? null),
            'operational_hours' => $this->cleanValue($settings['operational_hours'] ?? null),
            'operational_timezone' => $this->cleanValue($settings['operational_timezone'] ?? null),
        ];
    }

    private function cleanValue(?string $value): ?string
    {
        if ($value === null) {
            return null;
        }

        $trimmed = trim($value);

        return $trimmed === '' ? null : $trimmed;
    }
}
