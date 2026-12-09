<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('seed_batches', function (Blueprint $table) {
            $table->id();
            $table->foreignId('crop_id')->constrained()->cascadeOnDelete();
            $table->string('batch_code')->unique();
            $table->string('variety_name_kh');
            $table->string('producer_name');
            $table->string('origin_province')->default('Battambang');
            $table->decimal('germination_rate', 5, 2)->default(90.00);
            $table->date('production_date');
            $table->date('expiry_date');
            $table->boolean('is_authentic')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('seed_batches');
    }
};
