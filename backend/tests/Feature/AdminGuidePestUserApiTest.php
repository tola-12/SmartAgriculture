<?php

namespace Tests\Feature;

use App\Models\Crop;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AdminGuidePestUserApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_non_admin_cannot_access_guide_pest_or_user_admin_endpoints(): void
    {
        $crop = Crop::create([
            'name_en' => 'Rice',
            'name_kh' => 'ស្រូវ',
            'description_kh' => 'ដំណាំស្រូវ',
            'source_name' => 'Synthetic Sample Data',
        ]);

        $farmer = User::factory()->create(['role' => 'farmer']);
        Sanctum::actingAs($farmer);

        $this->postJson("/api/crops/{$crop->id}/guides", [
            'stage_name_kh' => 'រៀបចំដី',
            'step_order' => 1,
            'instructions_kh' => 'ភ្ជួរដី',
        ])->assertStatus(403)->assertJsonPath('status', 'error');

        $this->postJson("/api/crops/{$crop->id}/pests", [
            'name_kh' => 'មមាចត្នោត',
            'type' => 'pest',
            'symptoms_kh' => 'ស្លឹកលឿង',
            'prevention_kh' => 'កុំព្រោះញឹក',
            'treatment_kh' => 'បង្ហូរទឹកចេញ',
        ])->assertStatus(403)->assertJsonPath('status', 'error');

        $this->getJson('/api/admin/users')
            ->assertStatus(403)
            ->assertJsonPath('status', 'error');

        $this->patchJson("/api/admin/users/{$farmer->id}/role", ['role' => 'admin'])
            ->assertStatus(403)
            ->assertJsonPath('status', 'error');
    }

    public function test_admin_can_crud_cultivation_guides_and_partial_update(): void
    {
        $crop = Crop::create([
            'name_en' => 'Corn',
            'name_kh' => 'ពោត',
            'description_kh' => 'ដំណាំពោត',
            'source_name' => 'Synthetic Sample Data',
        ]);

        $admin = User::factory()->create(['role' => 'admin']);
        Sanctum::actingAs($admin);

        $createRes = $this->postJson("/api/crops/{$crop->id}/guides", [
            'stage_name_kh' => 'រៀបចំដី',
            'step_order' => 1,
            'instructions_kh' => 'ភ្ជួរដីជម្រៅ ២០ ស.ម',
            'duration_days' => 7,
        ]);

        $createRes->assertStatus(201)
            ->assertJsonPath('status', 'success')
            ->assertJsonPath('data.stage_name_kh', 'រៀបចំដី');

        $guideId = $createRes->json('data.id');

        $this->putJson("/api/guides/{$guideId}", [
            'duration_days' => 10,
        ])->assertStatus(200)
            ->assertJsonPath('data.duration_days', 10)
            ->assertJsonPath('data.stage_name_kh', 'រៀបចំដី');

        $this->deleteJson("/api/guides/{$guideId}")
            ->assertStatus(200)
            ->assertJsonPath('status', 'success');

        $this->assertDatabaseMissing('cultivation_guides', ['id' => $guideId]);
    }

    public function test_admin_can_crud_pests_and_diseases_with_partial_update(): void
    {
        $crop = Crop::create([
            'name_en' => 'Tomato',
            'name_kh' => 'ប៉េងប៉ោះ',
            'description_kh' => 'ដំណាំបន្លែ',
            'source_name' => 'Synthetic Sample Data',
        ]);

        $admin = User::factory()->create(['role' => 'admin']);
        Sanctum::actingAs($admin);

        $createRes = $this->postJson("/api/crops/{$crop->id}/pests", [
            'name_kh' => 'ជំងឺរលួយគល់',
            'type' => 'disease',
            'symptoms_kh' => 'ស្លឹកអុចត្នោត',
            'prevention_kh' => 'ដាំឆ្លាស់មុខ',
            'treatment_kh' => 'បាញ់ថ្នាំផ្សិត',
        ]);

        $createRes->assertStatus(201)
            ->assertJsonPath('status', 'success')
            ->assertJsonPath('data.type', 'disease');

        $pestId = $createRes->json('data.id');

        $this->putJson("/api/pests/{$pestId}", [
            'treatment_kh' => 'បេះស្លឹកឈឺដុតចោល',
        ])->assertStatus(200)
            ->assertJsonPath('data.treatment_kh', 'បេះស្លឹកឈឺដុតចោល')
            ->assertJsonPath('data.name_kh', 'ជំងឺរលួយគល់');

        $this->deleteJson("/api/pests/{$pestId}")
            ->assertStatus(200)
            ->assertJsonPath('status', 'success');

        $this->assertDatabaseMissing('pests_diseases', ['id' => $pestId]);
    }

    public function test_admin_can_list_users_and_update_other_user_role_but_not_self(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        $farmer = User::factory()->create(['role' => 'farmer']);
        Sanctum::actingAs($admin);

        $this->getJson('/api/admin/users')
            ->assertStatus(200)
            ->assertJsonPath('status', 'success')
            ->assertJsonCount(2, 'data');

        $this->patchJson("/api/admin/users/{$admin->id}/role", ['role' => 'farmer'])
            ->assertStatus(422)
            ->assertJsonPath('status', 'error');

        $this->patchJson("/api/admin/users/{$farmer->id}/role", ['role' => 'admin'])
            ->assertStatus(200)
            ->assertJsonPath('status', 'success')
            ->assertJsonPath('data.role', 'admin');

        $this->assertDatabaseHas('users', [
            'id' => $farmer->id,
            'role' => 'admin',
        ]);
    }
}
