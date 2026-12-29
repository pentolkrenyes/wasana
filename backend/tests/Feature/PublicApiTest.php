<?php

namespace Tests\Feature;

use App\Models\AppSetting;
use App\Models\Gallery;
use App\Models\Package;
use App\Models\PackageFeature;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class PublicApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_public_settings_accessible_without_auth_and_exposes_only_whitelisted_fields(): void
    {
        $this->seed(DatabaseSeeder::class);

        AppSetting::create(['setting_key' => 'description', 'setting_value' => 'Wedding organizer terpercaya.']);
        AppSetting::create(['setting_key' => 'operational_hours', 'setting_value' => '09:00 - 17:00 WIB']);

        // Internal/sensitive keys must never be leaked on public API.
        AppSetting::create(['setting_key' => 'api_secret_key', 'setting_value' => 'super-secret-value']);
        AppSetting::create(['setting_key' => 'db_password', 'setting_value' => 'secret-db-pass']);
        AppSetting::create(['setting_key' => 'internal_token', 'setting_value' => 'internal-token-123']);

        $response = $this->getJson('/api/v1/settings');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Informasi aplikasi berhasil diambil',
                'data' => [
                    'business_name' => 'WASANA Wedding Organizer',
                    'tagline' => 'Wujudkan Momen, Ciptakan Kenangan, Percayakan pada Kami.',
                    'description' => 'Wedding organizer terpercaya.',
                    'whatsapp_display' => '0858 6975 7356',
                    'whatsapp_number' => '6285869757356',
                    'whatsapp_url' => 'https://wa.me/6285869757356',
                    'operational_hours' => '09:00 - 17:00 WIB',
                    'operational_timezone' => 'Asia/Jakarta',
                ],
                'meta' => null,
            ])
            ->assertJsonMissingPath('data.api_secret_key')
            ->assertJsonMissingPath('data.db_password')
            ->assertJsonMissingPath('data.internal_token');

        $raw = $response->getContent();
        $this->assertStringNotContainsString('super-secret-value', $raw);
        $this->assertStringNotContainsString('secret-db-pass', $raw);
        $this->assertStringNotContainsString('internal-token-123', $raw);
    }

    public function test_public_packages_list_returns_only_active_non_deleted_packages_with_integer_prices(): void
    {
        $this->seed(DatabaseSeeder::class);

        $inactive = Package::factory()->inactive()->create([
            'name' => 'Paket Nonaktif',
            'price' => 1000000,
        ]);

        $softDeleted = Package::factory()->create([
            'name' => 'Paket Terarsip',
            'price' => 1200000,
        ]);
        $softDeleted->delete();

        $response = $this->getJson('/api/v1/packages');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Data paket berhasil diambil',
                'meta' => null,
            ]);

        $packages = $response->json('data');
        $this->assertCount(3, $packages);

        $names = array_column($packages, 'name');
        $this->assertSame(['Paket Aruna', 'Paket Maheswara', 'Paket Paramita'], $names);
        $this->assertNotContains($inactive->name, $names);
        $this->assertNotContains($softDeleted->name, $names);

        $this->assertIsInt($packages[0]['price']);
        $this->assertSame(1500000, $packages[0]['price']);
        $this->assertSame(2000000, $packages[1]['price']);
        $this->assertSame(2500000, $packages[2]['price']);

        $this->assertArrayNotHasKey('deleted_at', $packages[0]);
        $this->assertArrayNotHasKey('is_active', $packages[0]);
    }

    public function test_public_package_detail_returns_ordered_features_and_404_when_unavailable(): void
    {
        $package = Package::factory()->create([
            'name' => 'Paket Custom Sort',
            'price' => 3000000,
            'crew_count' => 7,
            'image' => 'packages/custom.jpg',
            'is_active' => true,
        ]);

        // Insert features intentionally out of sort_order sequence.
        PackageFeature::create(['package_id' => $package->id, 'feature_name' => 'Fitur Ketiga', 'sort_order' => 3]);
        PackageFeature::create(['package_id' => $package->id, 'feature_name' => 'Fitur Pertama', 'sort_order' => 1]);
        PackageFeature::create(['package_id' => $package->id, 'feature_name' => 'Fitur Kedua', 'sort_order' => 2]);

        $detail = $this->getJson("/api/v1/packages/{$package->id}");

        $detail->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Detail paket berhasil diambil',
                'data' => [
                    'id' => $package->id,
                    'name' => 'Paket Custom Sort',
                    'price' => 3000000,
                    'crew_count' => 7,
                    'is_placeholder_image' => false,
                ],
                'meta' => null,
            ]);

        $imageUrl = $detail->json('data.image_url');
        $this->assertIsString($imageUrl);
        $this->assertStringEndsWith('/storage/packages/custom.jpg', $imageUrl);

        // Regression test: media URL resolves to active emulator/LAN request host when APP_URL is localhost
        $emulatorDetail = $this->getJson("http://10.0.2.2:8010/api/v1/packages/{$package->id}");
        $emulatorDetail->assertStatus(200);
        $this->assertSame(
            'http://10.0.2.2:8010/storage/packages/custom.jpg',
            $emulatorDetail->json('data.image_url'),
        );

        $features = $detail->json('data.features');
        $this->assertSame(
            ['Fitur Pertama', 'Fitur Kedua', 'Fitur Ketiga'],
            array_column($features, 'feature_name'),
        );
        $this->assertSame([1, 2, 3], array_column($features, 'sort_order'));

        // Inactive package -> 404
        $inactive = Package::factory()->inactive()->create();
        $this->getJson("/api/v1/packages/{$inactive->id}")->assertStatus(404);

        // Soft-deleted package -> 404
        $package->delete();
        $this->getJson("/api/v1/packages/{$package->id}")->assertStatus(404);

        // Nonexistent and non-numeric ID -> 404
        $this->getJson('/api/v1/packages/999999')->assertStatus(404);
        $this->getJson('/api/v1/packages/invalid-id')->assertStatus(404);
    }

    public function test_public_gallery_returns_only_active_items_supports_filter_pagination_and_media_urls(): void
    {
        Gallery::create([
            'title' => '[Placeholder] Akad 1',
            'description' => 'Placeholder',
            'category' => 'Akad',
            'image' => 'placeholder://wasana/akad-1',
            'is_active' => true,
        ]);
        Gallery::create([
            'title' => 'Resepsi 1',
            'description' => 'Foto storage lokal',
            'category' => 'Resepsi',
            'image' => 'galleries/resepsi-1.jpg',
            'is_active' => true,
        ]);
        Gallery::create([
            'title' => 'Akad 2',
            'description' => 'Foto eksternal CDN',
            'category' => 'Akad',
            'image' => 'https://cdn.wasana.local/akad-2.jpg',
            'is_active' => true,
        ]);
        Gallery::create([
            'title' => 'Galeri Nonaktif',
            'description' => 'Tidak boleh muncul',
            'category' => 'Akad',
            'image' => 'galleries/hidden.jpg',
            'is_active' => false,
        ]);

        // Unfiltered pagination (page 1, per_page 2)
        $page1 = $this->getJson('/api/v1/gallery?per_page=2&page=1');
        $page1->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Data galeri berhasil diambil',
                'meta' => [
                    'current_page' => 1,
                    'per_page' => 2,
                    'total' => 3,
                    'last_page' => 2,
                    'from' => 1,
                    'to' => 2,
                ],
            ]);

        $items1 = $page1->json('data');
        $this->assertCount(2, $items1);

        // Placeholder item keeps image_url null and signals is_placeholder clearly
        $this->assertNull($items1[0]['image_url']);
        $this->assertTrue($items1[0]['is_placeholder']);
        $this->assertNotNull($items1[0]['placeholder_note']);
        $this->assertArrayNotHasKey('is_active', $items1[0]);

        // Stored public disk path resolves to /storage/... URL
        $this->assertStringEndsWith('/storage/galleries/resepsi-1.jpg', $items1[1]['image_url']);
        $this->assertFalse($items1[1]['is_placeholder']);
        $this->assertNull($items1[1]['placeholder_note']);

        // Category filter (case-insensitive)
        $filtered = $this->getJson('/api/v1/gallery?category=akad');
        $filtered->assertStatus(200)
            ->assertJsonPath('meta.total', 2);

        $filteredItems = $filtered->json('data');
        $this->assertSame(['[Placeholder] Akad 1', 'Akad 2'], array_column($filteredItems, 'title'));
        $this->assertSame('https://cdn.wasana.local/akad-2.jpg', $filteredItems[1]['image_url']);

        // Invalid pagination params -> 422
        $this->getJson('/api/v1/gallery?per_page=0')->assertStatus(422)->assertJsonValidationErrors(['per_page']);
        $this->getJson('/api/v1/gallery?per_page=51')->assertStatus(422)->assertJsonValidationErrors(['per_page']);
        $this->getJson('/api/v1/gallery?per_page=abc')->assertStatus(422)->assertJsonValidationErrors(['per_page']);
        $this->getJson('/api/v1/gallery?page=0')->assertStatus(422)->assertJsonValidationErrors(['page']);
    }

    public function test_packages_and_gallery_endpoints_prevent_n_plus_one_queries(): void
    {
        for ($i = 1; $i <= 10; $i++) {
            $pkg = Package::factory()->create(['price' => $i * 500000]);
            for ($j = 1; $j <= 5; $j++) {
                PackageFeature::create([
                    'package_id' => $pkg->id,
                    'feature_name' => "Fitur {$j}",
                    'sort_order' => $j,
                ]);
            }
        }

        Gallery::factory()->count(15)->create();

        DB::flushQueryLog();
        DB::enableQueryLog();

        $this->getJson('/api/v1/packages')->assertStatus(200);
        $packageQueryCount = count(DB::getQueryLog());
        $this->assertLessThanOrEqual(2, $packageQueryCount, 'Expected constant query count for packages list.');

        DB::flushQueryLog();
        $this->getJson('/api/v1/gallery?per_page=10')->assertStatus(200);
        $galleryQueryCount = count(DB::getQueryLog());
        $this->assertLessThanOrEqual(2, $galleryQueryCount, 'Expected constant query count for paginated gallery.');

        DB::disableQueryLog();
    }
}
