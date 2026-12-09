<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SeedBatch extends Model
{
    protected $fillable = [
        'crop_id',
        'batch_code',
        'variety_name_kh',
        'producer_name',
        'origin_province',
        'germination_rate',
        'production_date',
        'expiry_date',
        'is_authentic',
    ];

    protected $casts = [
        'germination_rate' => 'float',
        'is_authentic' => 'boolean',
    ];

    public function crop()
    {
        return $this->belongsTo(Crop::class);
    }
}
