<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Public\GalleryIndexRequest;
use App\Http\Resources\GalleryResource;
use App\Models\Gallery;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;

class GalleryController extends Controller
{
    public function index(GalleryIndexRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $perPage = (int) ($validated['per_page'] ?? GalleryIndexRequest::DEFAULT_PER_PAGE);
        $category = $validated['category'] ?? null;

        $query = Gallery::query()
            ->active()
            ->orderBy('id');

        if ($category !== null) {
            $query->whereRaw('LOWER(category) = ?', [mb_strtolower($category)]);
        }

        $paginator = $query->paginate($perPage);

        return ApiResponse::paginated(
            $paginator,
            GalleryResource::collection($paginator->getCollection()),
            'Data galeri berhasil diambil',
        );
    }
}
