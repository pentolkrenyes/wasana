<?php

namespace App\Models;

use App\Enums\BookingStatus;
use Database\Factories\BookingFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Booking extends Model
{
    /** @use HasFactory<BookingFactory> */
    use HasFactory;

    protected $fillable = [
        'booking_code',
        'idempotency_key',
        'user_id',
        'package_id',
        'bride_name',
        'groom_name',
        'phone',
        'event_type',
        'event_date',
        'event_time',
        'venue',
        'venue_address',
        'notes',
        'internal_note',
        'package_name_snapshot',
        'package_price_snapshot',
        'package_features_snapshot',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'event_date' => 'date:Y-m-d',
            'package_price_snapshot' => 'integer',
            'package_features_snapshot' => 'array',
            'status' => BookingStatus::class,
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function package(): BelongsTo
    {
        return $this->belongsTo(Package::class)->withTrashed();
    }

    public function statusLogs(): HasMany
    {
        return $this->hasMany(BookingStatusLog::class)
            ->orderBy('created_at')
            ->orderBy('id');
    }

    /**
     * Capture immutable package snapshot attributes from an active package.
     *
     * @return array{package_name_snapshot: string, package_price_snapshot: int, package_features_snapshot: list<string>}
     */
    public static function buildPackageSnapshot(Package $package): array
    {
        $features = $package->relationLoaded('features')
            ? $package->features
            : $package->features()->get();

        return [
            'package_name_snapshot' => $package->name,
            'package_price_snapshot' => $package->price,
            'package_features_snapshot' => $features
                ->pluck('feature_name')
                ->values()
                ->all(),
        ];
    }
}
