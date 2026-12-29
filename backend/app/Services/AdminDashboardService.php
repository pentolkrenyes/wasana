<?php

namespace App\Services;

use App\Enums\BookingStatus;
use App\Enums\UserRole;
use App\Models\Booking;
use App\Models\Package;
use App\Models\User;

class AdminDashboardService
{
    /**
     * Gather aggregated dashboard statistics and recent/upcoming booking lists in Asia/Jakarta.
     *
     * @return array<string, mixed>
     */
    public function getSummary(): array
    {
        $todayJakarta = now('Asia/Jakarta')->toDateString();

        $totalClients = User::query()
            ->where('role', UserRole::Customer)
            ->count();

        $statusCounts = Booking::query()
            ->selectRaw('status, COUNT(*) as aggregate')
            ->groupBy('status')
            ->pluck('aggregate', 'status');

        $countsByStatus = [];
        $statusSummary = [];
        $totalBookings = 0;

        foreach (BookingStatus::cases() as $status) {
            $count = (int) ($statusCounts[$status->value] ?? 0);
            $countsByStatus[$status->value] = $count;
            $totalBookings += $count;

            $statusSummary[] = [
                'status' => $status->value,
                'label' => $status->label(),
                'count' => $count,
            ];
        }

        $activeBookings = $totalBookings - $countsByStatus[BookingStatus::Cancelled->value];

        $upcomingEventsCount = Booking::query()
            ->where('status', BookingStatus::Confirmed)
            ->whereDate('event_date', '>=', $todayJakarta)
            ->count();

        $activePackagesCount = Package::query()
            ->active()
            ->count();

        $recentBookings = Booking::query()
            ->select([
                'id',
                'booking_code',
                'bride_name',
                'groom_name',
                'event_date',
                'package_name_snapshot',
                'package_price_snapshot',
                'status',
                'created_at',
            ])
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->limit(5)
            ->get();

        $upcomingEvents = Booking::query()
            ->select([
                'id',
                'booking_code',
                'bride_name',
                'groom_name',
                'event_date',
                'event_time',
                'venue',
                'package_name_snapshot',
                'status',
            ])
            ->where('status', BookingStatus::Confirmed)
            ->whereDate('event_date', '>=', $todayJakarta)
            ->orderBy('event_date')
            ->orderBy('event_time')
            ->orderBy('id')
            ->limit(5)
            ->get();

        return [
            'statistics' => [
                'total_clients' => $totalClients,
                'total_bookings' => $totalBookings,
                'active_bookings' => $activeBookings,
                'pending_bookings' => $countsByStatus[BookingStatus::Pending->value],
                'contacted_bookings' => $countsByStatus[BookingStatus::Contacted->value],
                'negotiation_bookings' => $countsByStatus[BookingStatus::Negotiation->value],
                'waiting_confirmation_bookings' => $countsByStatus[BookingStatus::WaitingConfirmation->value],
                'confirmed_bookings' => $countsByStatus[BookingStatus::Confirmed->value],
                'completed_bookings' => $countsByStatus[BookingStatus::Completed->value],
                'cancelled_bookings' => $countsByStatus[BookingStatus::Cancelled->value],
                'upcoming_events' => $upcomingEventsCount,
                'active_packages' => $activePackagesCount,
            ],
            'status_summary' => $statusSummary,
            'recent_bookings' => $recentBookings,
            'upcoming_events' => $upcomingEvents,
        ];
    }
}
