<?php

namespace App\Services;

use App\Enums\BookingStatus;
use App\Enums\UserRole;
use App\Models\Booking;
use App\Models\User;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;

class AdminClientService
{
    /**
     * List customer accounts with search, registration date filter, pagination, and booking summary.
     *
     * @param  array<string, mixed>  $filters
     */
    public function paginateCustomers(array $filters, int $perPage): LengthAwarePaginator
    {
        $query = User::query()
            ->where('role', UserRole::Customer)
            ->withCount('bookings')
            ->with('latestBooking')
            ->orderByDesc('created_at')
            ->orderByDesc('id');

        if (! empty($filters['search'])) {
            $escaped = str_replace(['\\', '%', '_'], ['\\\\', '\\%', '\\_'], mb_strtolower((string) $filters['search']));
            $pattern = '%'.$escaped.'%';

            $query->where(function (Builder $sub) use ($pattern): void {
                $sub->whereRaw('LOWER(name) LIKE ?', [$pattern])
                    ->orWhereRaw('LOWER(phone) LIKE ?', [$pattern])
                    ->orWhereRaw("LOWER(COALESCE(email, '')) LIKE ?", [$pattern]);
            });
        }

        $dateFrom = $filters['date_from'] ?? $filters['registered_from'] ?? null;
        $dateTo = $filters['date_to'] ?? $filters['registered_to'] ?? null;

        if (! empty($dateFrom)) {
            $query->whereDate('created_at', '>=', $dateFrom);
        }

        if (! empty($dateTo)) {
            $query->whereDate('created_at', '<=', $dateTo);
        }

        return $query->paginate($perPage);
    }

    /**
     * Load a single customer account with booking history and status breakdown.
     *
     * @return array{client: User, status_summary: list<array{status: string, label: string, count: int}>}|null
     */
    public function findCustomerDetail(int $clientId): ?array
    {
        $client = User::query()
            ->where('role', UserRole::Customer)
            ->withCount('bookings')
            ->with([
                'latestBooking',
                'bookings' => fn ($q) => $q
                    ->with('statusLogs.changer')
                    ->orderByDesc('created_at')
                    ->orderByDesc('id'),
            ])
            ->find($clientId);

        if (! $client) {
            return null;
        }

        $statusCounts = Booking::query()
            ->where('user_id', $client->id)
            ->selectRaw('status, COUNT(*) as aggregate')
            ->groupBy('status')
            ->pluck('aggregate', 'status');

        $statusSummary = [];
        foreach (BookingStatus::cases() as $status) {
            $statusSummary[] = [
                'status' => $status->value,
                'label' => $status->label(),
                'count' => (int) ($statusCounts[$status->value] ?? 0),
            ];
        }

        return [
            'client' => $client,
            'status_summary' => $statusSummary,
        ];
    }
}
