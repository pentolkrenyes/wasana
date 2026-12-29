<?php

namespace App\Services;

use App\Models\Package;
use App\Support\PublicMediaUrl;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Throwable;

class AdminPackageService
{
    /**
     * Create a new wedding package with ordered features and optional image upload.
     *
     * @param  array<string, mixed>  $validated
     */
    public function create(array $validated, ?UploadedFile $imageFile = null): Package
    {
        $storedPath = $imageFile !== null ? $imageFile->store('packages', 'public') : null;

        try {
            return DB::transaction(function () use ($validated, $storedPath): Package {
                $name = trim((string) $validated['name']);

                $package = Package::create([
                    'name' => $name,
                    'slug' => $this->generateUniqueSlug($name),
                    'description' => trim((string) $validated['description']),
                    'price' => (int) $validated['price'],
                    'crew_count' => (int) $validated['crew_count'],
                    'image' => $storedPath ?? $this->normalizeImageString($validated['image'] ?? null),
                    'is_active' => array_key_exists('is_active', $validated) ? (bool) $validated['is_active'] : true,
                ]);

                $this->syncFeatures($package, $validated['features']);

                return $package->load('features')->loadCount('bookings');
            });
        } catch (Throwable $e) {
            if ($storedPath !== null) {
                Storage::disk('public')->delete($storedPath);
            }

            throw $e;
        }
    }

    /**
     * Update an existing package and its features without altering historical booking snapshots.
     *
     * @param  array<string, mixed>  $validated
     */
    public function update(Package $package, array $validated, ?UploadedFile $imageFile = null): Package
    {
        $oldImagePath = $package->image;
        $newStoredPath = $imageFile !== null ? $imageFile->store('packages', 'public') : null;

        try {
            $updated = DB::transaction(function () use ($package, $validated, $newStoredPath): Package {
                $updates = [];

                if (array_key_exists('name', $validated)) {
                    $name = trim((string) $validated['name']);
                    $updates['name'] = $name;
                    if ($name !== $package->name) {
                        $updates['slug'] = $this->generateUniqueSlug($name, $package->id);
                    }
                }

                if (array_key_exists('description', $validated)) {
                    $updates['description'] = trim((string) $validated['description']);
                }

                if (array_key_exists('price', $validated)) {
                    $updates['price'] = (int) $validated['price'];
                }

                if (array_key_exists('crew_count', $validated)) {
                    $updates['crew_count'] = (int) $validated['crew_count'];
                }

                if (array_key_exists('is_active', $validated)) {
                    $updates['is_active'] = (bool) $validated['is_active'];
                }

                if ($newStoredPath !== null) {
                    $updates['image'] = $newStoredPath;
                } elseif (array_key_exists('image', $validated)) {
                    $updates['image'] = $this->normalizeImageString($validated['image']);
                }

                if ($updates !== []) {
                    $package->update($updates);
                }

                if (array_key_exists('features', $validated)) {
                    $this->syncFeatures($package, $validated['features']);
                }

                return $package->fresh(['features'])->loadCount('bookings');
            });
        } catch (Throwable $e) {
            if ($newStoredPath !== null) {
                Storage::disk('public')->delete($newStoredPath);
            }

            throw $e;
        }

        if ($newStoredPath !== null && $oldImagePath !== null && $oldImagePath !== $newStoredPath) {
            $this->deleteStoredLocalImageIfManaged($oldImagePath);
        }

        return $updated;
    }

    /**
     * Safely deactivate and soft-delete (archive) a package without breaking booking history.
     *
     * @return array{package: Package, had_bookings: bool}
     */
    public function archive(Package $package): array
    {
        return DB::transaction(function () use ($package): array {
            $hadBookings = $package->bookings()->exists();

            $package->forceFill(['is_active' => false])->save();
            $package->delete();

            return [
                'package' => $package->fresh('features'),
                'had_bookings' => $hadBookings,
            ];
        });
    }

    /**
     * @param  list<string>  $features
     */
    private function syncFeatures(Package $package, array $features): void
    {
        $package->features()->delete();

        foreach (array_values($features) as $index => $featureName) {
            $package->features()->create([
                'feature_name' => trim((string) $featureName),
                'sort_order' => $index + 1,
            ]);
        }
    }

    private function generateUniqueSlug(string $name, ?int $ignorePackageId = null): string
    {
        $base = Str::slug($name);
        if ($base === '') {
            $base = 'paket';
        }

        $candidate = $base;
        $counter = 2;

        while ($this->slugExists($candidate, $ignorePackageId)) {
            $candidate = "{$base}-{$counter}";
            $counter++;
        }

        return $candidate;
    }

    private function slugExists(string $slug, ?int $ignorePackageId): bool
    {
        return Package::withTrashed()
            ->where('slug', $slug)
            ->when($ignorePackageId !== null, fn ($q) => $q->where('id', '!=', $ignorePackageId))
            ->exists();
    }

    private function normalizeImageString(mixed $value): ?string
    {
        if (! is_string($value)) {
            return null;
        }

        $trimmed = trim($value);

        return $trimmed === '' ? null : $trimmed;
    }

    private function deleteStoredLocalImageIfManaged(string $path): void
    {
        $trimmed = trim($path);
        if (
            $trimmed === '' ||
            str_starts_with($trimmed, 'http://') ||
            str_starts_with($trimmed, 'https://') ||
            PublicMediaUrl::isPlaceholder($trimmed)
        ) {
            return;
        }

        $normalized = ltrim($trimmed, '/');
        if (str_starts_with($normalized, 'storage/')) {
            $normalized = substr($normalized, strlen('storage/'));
        }

        if ($normalized === '' || str_contains($normalized, '..') || str_contains($normalized, '\\')) {
            return;
        }

        if (Storage::disk('public')->exists($normalized)) {
            Storage::disk('public')->delete($normalized);
        }
    }
}
