<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Log;
use Tests\TestCase;

class HealthCheckTest extends TestCase
{
    public function test_api_health_endpoint_returns_expected_structure_and_timezone(): void
    {
        $response = $this->getJson('/api/v1/health');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'WASANA API berjalan normal',
                'data' => [
                    'status' => 'ok',
                    'timezone' => 'Asia/Jakarta',
                ],
                'meta' => null,
            ])
            ->assertJsonStructure([
                'success',
                'message',
                'data' => ['service', 'status', 'timezone', 'timestamp'],
                'meta',
            ]);
    }

    public function test_unknown_api_route_returns_standard_json_not_found(): void
    {
        $response = $this->getJson('/api/v1/route-yang-tidak-ada');

        $response->assertStatus(404)
            ->assertJson([
                'success' => false,
                'message' => 'Endpoint atau data tidak ditemukan',
            ]);
    }

    public function test_application_logging_channel_writes_without_error(): void
    {
        Log::info('Phase 1 health logging check');

        $this->assertTrue(true);
    }
}
