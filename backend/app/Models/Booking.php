<?php

namespace App\Models;

use App\Enums\BookingStatus;
use Carbon\CarbonInterface;
use Database\Factories\BookingFactory;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Carbon;

class Booking extends Model
{
    /** @use HasFactory<BookingFactory> */
    use HasFactory;

    protected $fillable = [
        'booking_code',
        'idempotency_key',
        'idempotency_hash',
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
        'confirmed_event_date',
    ];

    protected function casts(): array
    {
        return [
            'event_date' => 'date:Y-m-d',
            'confirmed_event_date' => 'date:Y-m-d',
            'package_price_snapshot' => 'integer',
            'package_features_snapshot' => 'array',
            'status' => BookingStatus::class,
        ];
    }

    protected static function booted(): void
    {
        static::saving(function (self $booking): void {
            $status = $booking->status instanceof BookingStatus
                ? $booking->status
                : BookingStatus::tryFrom((string) $booking->status);

            if ($status === BookingStatus::Confirmed && $booking->event_date !== null) {
                $booking->confirmed_event_date = $booking->event_date instanceof CarbonInterface
                    ? $booking->event_date->format('Y-m-d')
                    : Carbon::parse((string) $booking->event_date)->format('Y-m-d');
            } else {
                $booking->confirmed_event_date = null;
            }
        });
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
     * Apply shared listing filters (status & event_date range) consistently across customer and admin endpoints.
     *
     * @param  array{status?: ?string, date_from?: ?string, date_to?: ?string}  $filters
     */
    public function scopeFilterListing(Builder $query, array $filters): Builder
    {
        if (! empty($filters['status'])) {
            $query->where('status', $filters['status']);
        }

        if (! empty($filters['date_from'])) {
            $query->whereDate('event_date', '>=', $filters['date_from']);
        }

        if (! empty($filters['date_to'])) {
            $query->whereDate('event_date', '<=', $filters['date_to']);
        }

        return $query;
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
