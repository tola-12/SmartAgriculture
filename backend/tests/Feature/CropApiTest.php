<?php

namespace Tests\Feature;

use App\Models\Crop;
use App\Models\CultivationGuide;
use App\Models\PestDisease;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class CropApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_public_can_list_and_view_crop_with_guides_and_pests(): void
    {
        $crop = Crop::create([
            'name_en' => 'Rice',
            'name_kh' => 'ស្រូវ',
            'scientific_name' => 'Oryza sativa',
            'description_kh' => 'ដំណាំស្រូវ',
            'source_name' => 'Synthetic Sample Data',
            'is_verified' => true,
        ]);

        CultivationGuide::create([
            'crop_id' => $crop->id,
            'stage_name_kh' => 'រៀបចំដី',
            'step_order' => 1,
            'instructions_kh' => 'ភ្ជួរដីឱ្យស្អាត',
            'duration_days' => 14,
        ]);

        PestDisease::create([
            'crop_id' => $crop->id,
            'name_kh' => 'មមាចត្នោត',
            'type' => 'pest',
            'symptoms_kh' => 'ស្លឹកលឿង',
            'prevention_kh' => 'កុំព្រោះញឹក',
            'treatment_kh' => 'បង្ហូរទឹកចេញ',
        ]);

        $this->getJson('/api/crops')
            ->assertStatus(200)
            ->assertJsonPath('status', 'success')
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.is_verified', true);

        $this->getJson("/api/crops/{$crop->id}")
            ->assertStatus(200)
            ->assertJsonPath('status', 'success')
            ->assertJsonCount(1, 'data.cultivation_guides')
            ->assertJsonCount(1, 'data.pests_diseases');
    }

    public function test_guest_and_farmer_cannot_create_update_or_delete_crops(): void
    {
        $crop = Crop::create([
            'name_en' => 'Tomato',
            'name_kh' => 'ប៉េងប៉ោះ',
            'description_kh' => 'ដំណាំបន្លែ',
            'source_name' => 'Synthetic Sample Data',
        ]);

        $this->postJson('/api/crops', [
            'name_en' => 'Corn',
            'name_kh' => 'ពោត',
            'description_kh' => 'ដំណាំពោត',
        ])->assertStatus(401);

        $farmer = User::factory()->create(['role' => 'farmer']);
        Sanctum::actingAs($farmer);

        $this->postJson('/api/crops', [
            'name_en' => 'Corn',
            'name_kh' => 'ពោត',
            'description_kh' => 'ដំណាំពោត',
        ])->assertStatus(403);

        $this->putJson("/api/crops/{$crop->id}", ['name_en' => 'Updated'])
            ->assertStatus(403);

        $this->deleteJson("/api/crops/{$crop->id}")
            ->assertStatus(403);
    }

    public function test_admin_can_create_update_and_delete_crops_with_default_source_name(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        Sanctum::actingAs($admin);

        $createResponse = $this->postJson('/api/crops', [
            'name_en' => 'Corn',
            'name_kh' => 'ពោត',
            'description_kh' => 'ដំណាំពោត',
            'source_name' => '',
            'is_verified' => true,
        ]);

        $createResponse->assertStatus(201)
            ->assertJsonPath('data.source_name', 'Synthetic Sample Data')
            ->assertJsonPath('data.is_verified', true);

        $cropId = $createResponse->json('data.id');

        $updateResponse = $this->putJson("/api/crops/{$cropId}", [
            'name_en' => 'Sweet Corn',
            'source_name' => '',
        ]);

        $updateResponse->assertStatus(200)
            ->assertJsonPath('data.name_en', 'Sweet Corn')
            ->assertJsonPath('data.source_name', 'Synthetic Sample Data');

        $this->deleteJson("/api/crops/{$cropId}")
            ->assertStatus(200)
            ->assertJsonPath('status', 'success');

        $this->assertDatabaseMissing('crops', ['id' => $cropId]);
    }
}
