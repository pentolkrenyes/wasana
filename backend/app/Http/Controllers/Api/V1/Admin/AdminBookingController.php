<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Enums\BookingStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Admin\AdminBookingIndexRequest;
use App\Http\Requests\Api\V1\Admin\UpdateBookingStatusRequest;
use App\Http\Resources\AdminBookingResource;
use App\Models\Booking;
use App\Services\BookingService;
use App\Support\ApiResponse;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;

class AdminBookingController extends Controller
{
    public function __construct(private readonly BookingService $bookingService) {}

    public function index(AdminBookingIndexRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $perPage = (int) ($validated['per_page'] ?? AdminBookingIndexRequest::DEFAULT_PER_PAGE);
        $search = $validated['search'] ?? null;

        $query = Booking::query()
            ->with(['user', 'statusLogs.changer'])
            ->filterListing($validated)
            ->orderByDesc('created_at')
            ->orderByDesc('id');

        if ($search !== null) {
            $escaped = str_replace(['\\', '%', '_'], ['\\\\', '\\%', '\\_'], mb_strtolower($search));
            $pattern = '%'.$escaped.'%';

            $query->where(function (Builder $sub) use ($pattern): void {
                $sub->whereRaw('LOWER(booking_code) LIKE ?', [$pattern])
                    ->orWhereRaw('LOWER(bride_name) LIKE ?', [$pattern])
                    ->orWhereRaw('LOWER(groom_name) LIKE ?', [$pattern])
                    ->orWhereRaw('LOWER(phone) LIKE ?', [$pattern])
                    ->orWhereHas('user', function (Builder $userQuery) use ($pattern): void {
                        $userQuery->whereRaw('LOWER(name) LIKE ?', [$pattern])
                            ->orWhereRaw('LOWER(phone) LIKE ?', [$pattern]);
                    });
            });
        }

        $paginator = $query->paginate($perPage);

        return ApiResponse::paginated(
            $paginator,
            AdminBookingResource::collection($paginator->getCollection()),
            'Daftar booking berhasil diambil',
        );
    }

    public function show(string $id): JsonResponse
    {
        if (! ctype_digit($id)) {
            return ApiResponse::error('Booking tidak ditemukan', 404);
        }

        $booking = Booking::query()
            ->with(['user', 'statusLogs.changer'])
            ->find((int) $id);

        if (! $booking) {
            return ApiResponse::error('Booking tidak ditemukan', 404);
        }

        return ApiResponse::success(
            new AdminBookingResource($booking),
            'Detail booking berhasil diambil',
        );
    }

    public function updateStatus(UpdateBookingStatusRequest $request, string $id): JsonResponse
    {
        if (! ctype_digit($id)) {
            return ApiResponse::error('Booking tidak ditemukan', 404);
        }

        $booking = Booking::find((int) $id);
        if (! $booking) {
            return ApiResponse::error('Booking tidak ditemukan', 404);
        }

        $validated = $request->validated();
        $targetStatus = BookingStatus::from((string) $validated['status']);

        $updated = $this->bookingService->updateStatusByAdmin(
            booking: $booking,
            admin: $request->user(),
            targetStatus: $targetStatus,
            note: $validated['note'] ?? null,
            hasInternalNote: array_key_exists('internal_note', $validated),
            internalNote: $validated['internal_note'] ?? null,
        );

        return ApiResponse::success(
            new AdminBookingResource($updated),
            'Status booking berhasil diperbarui',
        );
    }
}
