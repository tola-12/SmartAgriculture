<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Crop extends Model
{
    //
    protected $fillable = [
        'name_en',
        'name_kh',
        'scientific_name',
        'description_kh',
        'image_url',
        'source_name',
        'is_verified',
    ];

    protected function casts(): array
    {
        return [
            'is_verified' => 'boolean',
        ];
    }

    public function cultivationGuides()
    {
        return $this->hasMany(CultivationGuide::class)->orderBy('step_order');
    }

    public function pestsDiseases()
    {
        return $this->hasMany(PestDisease::class);
    }

    public function seedBatches()
    {
        return $this->hasMany(SeedBatch::class);
    }
}
