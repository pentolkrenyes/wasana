<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Admin\AdminPackageIndexRequest;
use App\Http\Requests\Api\V1\Admin\StorePackageRequest;
use App\Http\Requests\Api\V1\Admin\UpdatePackageRequest;
use App\Http\Resources\AdminPackageResource;
use App\Models\Package;
use App\Services\AdminPackageService;
use App\Support\ApiResponse;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;

class AdminPackageController extends Controller
{
    public function __construct(private readonly AdminPackageService $packageService) {}

    public function index(AdminPackageIndexRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $perPage = (int) ($validated['per_page'] ?? AdminPackageIndexRequest::DEFAULT_PER_PAGE);

        $query = Package::query()
            ->with('features')
            ->withCount('bookings')
            ->orderByDesc('is_active')
            ->orderBy('price')
            ->orderBy('id');

        if (array_key_exists('is_active', $validated) && $validated['is_active'] !== null) {
            $query->where('is_active', (bool) $validated['is_active']);
        }

        if (! empty($validated['search'])) {
            $escaped = str_replace(['\\', '%', '_'], ['\\\\', '\\%', '\\_'], mb_strtolower((string) $validated['search']));
            $pattern = '%'.$escaped.'%';

            $query->where(function (Builder $sub) use ($pattern): void {
                $sub->whereRaw('LOWER(name) LIKE ?', [$pattern])
                    ->orWhereRaw('LOWER(slug) LIKE ?', [$pattern])
                    ->orWhereRaw("LOWER(COALESCE(description, '')) LIKE ?", [$pattern]);
            });
        }

        $paginator = $query->paginate($perPage);

        return ApiResponse::paginated(
            $paginator,
            AdminPackageResource::collection($paginator->getCollection()),
            'Daftar paket admin berhasil diambil',
        );
    }

    public function store(StorePackageRequest $request): JsonResponse
    {
        $package = $this->packageService->create(
            $request->validated(),
            $request->file('image'),
        );

        return ApiResponse::success(
            new AdminPackageResource($package),
            'Paket berhasil ditambahkan',
            201,
        );
    }

    public function show(string $id): JsonResponse
    {
        if (! ctype_digit($id)) {
            return ApiResponse::error('Paket tidak ditemukan', 404);
        }

        $package = Package::query()
            ->with('features')
            ->withCount('bookings')
            ->find((int) $id);

        if (! $package) {
            return ApiResponse::error('Paket tidak ditemukan', 404);
        }

        return ApiResponse::success(
            new AdminPackageResource($package),
            'Detail paket admin berhasil diambil',
        );
    }

    public function update(UpdatePackageRequest $request, string $id): JsonResponse
    {
        if (! ctype_digit($id)) {
            return ApiResponse::error('Paket tidak ditemukan', 404);
        }

        $package = Package::find((int) $id);
        if (! $package) {
            return ApiResponse::error('Paket tidak ditemukan', 404);
        }

        $updated = $this->packageService->update(
            $package,
            $request->validated(),
            $request->file('image'),
        );

        return ApiResponse::success(
            new AdminPackageResource($updated),
            'Paket berhasil diperbarui',
        );
    }

    public function destroy(string $id): JsonResponse
    {
        if (! ctype_digit($id)) {
            return ApiResponse::error('Paket tidak ditemukan', 404);
        }

        $package = Package::find((int) $id);
        if (! $package) {
            return ApiResponse::error('Paket tidak ditemukan', 404);
        }

        $result = $this->packageService->archive($package);
        $message = $result['had_bookings']
            ? 'Paket memiliki histori booking sehingga dinonaktifkan dan diarsipkan tanpa menghapus histori'
            : 'Paket berhasil dinonaktifkan dan diarsipkan';

        return ApiResponse::success(
            new AdminPackageResource($result['package']),
            $message,
        );
    }
}
