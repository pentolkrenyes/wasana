<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Admin\AdminClientIndexRequest;
use App\Http\Resources\AdminClientDetailResource;
use App\Http\Resources\AdminClientResource;
use App\Services\AdminClientService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;

class AdminClientController extends Controller
{
    public function __construct(private readonly AdminClientService $clientService) {}

    public function index(AdminClientIndexRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $perPage = (int) ($validated['per_page'] ?? AdminClientIndexRequest::DEFAULT_PER_PAGE);

        $paginator = $this->clientService->paginateCustomers($validated, $perPage);

        return ApiResponse::paginated(
            $paginator,
            AdminClientResource::collection($paginator->getCollection()),
            'Daftar klien berhasil diambil',
        );
    }

    public function show(string $id): JsonResponse
    {
        if (! ctype_digit($id)) {
            return ApiResponse::error('Klien tidak ditemukan', 404);
        }

        $detail = $this->clientService->findCustomerDetail((int) $id);

        if ($detail === null) {
            return ApiResponse::error('Klien tidak ditemukan', 404);
        }

        return ApiResponse::success(
            new AdminClientDetailResource($detail),
            'Detail klien berhasil diambil',
        );
    }
}
