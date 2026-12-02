<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CultivationGuide extends Model
{
    //
    protected $fillable = ['crop_id', 'stage_name_kh', 'step_order', 'instructions_kh', 'duration_days'];

    public function crop()
    {
        return $this->belongsTo(Crop::class);
    }
}
