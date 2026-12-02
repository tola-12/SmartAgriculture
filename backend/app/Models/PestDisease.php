<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PestDisease extends Model
{
    protected $table = 'pests_diseases';

    protected $fillable = ['crop_id', 'name_kh', 'type', 'symptoms_kh', 'prevention_kh', 'treatment_kh'];

    public function crop()
    {
        return $this->belongsTo(Crop::class);
    }
}
