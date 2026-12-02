<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('cultivation_guides', function (Blueprint $table) {
            $table->id();
            $table->foreignId('crop_id')->constrained('crops')->onDelete('cascade');
            $table->string('stage_name_kh');      // ឧ. ការរៀបចំដី, ការសាបព្រោះ, ការថែទាំ
            $table->integer('step_order')->default(1);
            $table->text('instructions_kh');      // សេចក្តីណែនាំលម្អិត
            $table->integer('duration_days')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('cultivation_guides');
    }
};
