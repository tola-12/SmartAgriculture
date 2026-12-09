<?php

namespace Tests\Feature;

use App\Models\Crop;
use App\Models\SeedBatch;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class SeedBatchAndWebPortalTest extends TestCase
{
    use RefreshDatabase;

    public function test_public_can_verify_seed_batch_via_api_and_web(): void
    {
        $crop = Crop::create([
            'name_en' => 'Corn',
            'name_kh' => 'ពោត',
            'description_kh' => 'ដំណាំពោត',
            'source_name' => 'NUBB',
            'is_verified' => true,
        ]);

        SeedBatch::create([
            'crop_id' => $crop->id,
            'batch_code' => 'NUBB-CORN-2026-001',
            'variety_name_kh' => 'ពូជពោតកូនកាត់ NUBB-H1',
            'producer_name' => 'NUBB Seed Lab',
            'origin_province' => 'Battambang',
            'germination_rate' => 93.5,
            'production_date' => '2026-01-15',
            'expiry_date' => '2027-01-15',
            'is_authentic' => true,
        ]);

        SeedBatch::create([
            'crop_id' => $crop->id,
            'batch_code' => 'FAKE-BATCH-001',
            'variety_name_kh' => 'ពូជសាកល្បង',
            'producer_name' => 'Unknown',
            'origin_province' => 'Unknown',
            'germination_rate' => 45.0,
            'production_date' => '2025-01-01',
            'expiry_date' => '2026-01-01',
            'is_authentic' => false,
        ]);

        $this->getJson('/api/batches/verify/NUBB-CORN-2026-001')
            ->assertStatus(200)
            ->assertJsonPath('status', 'success')
            ->assertJsonPath('data.batch_code', 'NUBB-CORN-2026-001')
            ->assertJsonPath('data.crop.name_en', 'Corn');

        $this->getJson('/api/batches/verify/UNKNOWN-CODE')
            ->assertStatus(404)
            ->assertJsonPath('status', 'error');

        $this->get('/?search=ពោត')
            ->assertStatus(200)
            ->assertSee('ពោត');

        $this->get('/verify-seed?code=NUBB-CORN-2026-001')
            ->assertStatus(200)
            ->assertSee('Verified Authentic');

        $this->get('/verify-seed?code=FAKE-BATCH-001')
            ->assertStatus(200)
            ->assertSee('Not Authentic')
            ->assertDontSee('Verified Authentic');
    }

    public function test_admin_can_manage_seed_batches_and_upload_crop_image(): void
    {
        Storage::fake('public');

        $crop = Crop::create([
            'name_en' => 'Rice',
            'name_kh' => 'ស្រូវ',
            'description_kh' => 'ដំណាំស្រូវ',
            'source_name' => 'MAFF',
        ]);

        $farmer = User::factory()->create(['role' => 'farmer']);
        Sanctum::actingAs($farmer);

        $this->getJson('/api/admin/batches')->assertStatus(403);
        $this->postJson('/api/crops/upload-image', [])->assertStatus(403);

        $admin = User::factory()->create(['role' => 'admin']);
        Sanctum::actingAs($admin);

        $createRes = $this->postJson('/api/admin/batches', [
            'crop_id' => $crop->id,
            'batch_code' => 'RICE-2026-999',
            'variety_name_kh' => 'ផ្ការំដួល',
            'producer_name' => 'CARDI',
            'origin_province' => 'Kandal',
            'germination_rate' => 95,
            'production_date' => '2026-02-01',
            'expiry_date' => '2027-02-01',
        ]);

        $createRes->assertStatus(201)
            ->assertJsonPath('data.batch_code', 'RICE-2026-999');

        $batchId = $createRes->json('data.id');

        $this->getJson('/api/admin/batches')
            ->assertStatus(200)
            ->assertJsonCount(1, 'data');

        $this->deleteJson("/api/admin/batches/{$batchId}")
            ->assertStatus(200);

        $this->assertDatabaseMissing('seed_batches', ['id' => $batchId]);

        $uploadRes = $this->postJson('/api/crops/upload-image', [
            'image' => UploadedFile::fake()->image('rice.jpg'),
        ]);

        $uploadRes->assertStatus(201)
            ->assertJsonPath('status', 'success')
            ->assertJsonStructure(['image_url']);
    }

    public function test_web_admin_routes_require_admin_role(): void
    {
        $farmer = User::factory()->create(['role' => 'farmer']);
        $this->actingAs($farmer)
            ->get('/admin/dashboard')
            ->assertStatus(403);

        $admin = User::factory()->create(['role' => 'admin']);
        $this->actingAs($admin)
            ->get('/admin/dashboard')
            ->assertStatus(200);
    }
}
