<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Booking\CustomerBookingIndexRequest;
use App\Http\Requests\Api\V1\Booking\StoreBookingRequest;
use App\Http\Resources\CustomerBookingResource;
use App\Models\Booking;
use App\Services\BookingService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CustomerBookingController extends Controller
{
    public function __construct(private readonly BookingService $bookingService) {}

    public function store(StoreBookingRequest $request): JsonResponse
    {
        $result = $this->bookingService->createCustomerBooking(
            $request->user(),
            $request->validated(),
            $request->header('Idempotency-Key'),
        );

        return ApiResponse::success(
            new CustomerBookingResource($result['booking']),
            $result['created'] ? 'Booking berhasil dibuat' : 'Booking sudah tercatat sebelumnya',
            $result['created'] ? 201 : 200,
        );
    }

    public function index(CustomerBookingIndexRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $perPage = (int) ($validated['per_page'] ?? CustomerBookingIndexRequest::DEFAULT_PER_PAGE);

        $paginator = Booking::query()
            ->where('user_id', $request->user()->id)
            ->with('statusLogs')
            ->filterListing($validated)
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->paginate($perPage);

        return ApiResponse::paginated(
            $paginator,
            CustomerBookingResource::collection($paginator->getCollection()),
            'Daftar booking Anda berhasil diambil',
        );
    }

    public function show(Request $request, string $id): JsonResponse
    {
        if (! ctype_digit($id)) {
            return ApiResponse::error('Booking tidak ditemukan', 404);
        }

        $booking = Booking::query()
            ->where('user_id', $request->user()->id)
            ->with('statusLogs')
            ->find((int) $id);

        if (! $booking) {
            return ApiResponse::error('Booking tidak ditemukan', 404);
        }

        return ApiResponse::success(
            new CustomerBookingResource($booking),
            'Detail booking berhasil diambil',
        );
    }
}
