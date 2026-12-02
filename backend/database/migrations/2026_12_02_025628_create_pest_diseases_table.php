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
        Schema::create('pests_diseases', function (Blueprint $table) {
            $table->id();
            $table->foreignId('crop_id')->constrained('crops')->onDelete('cascade');
            $table->string('name_kh');            // ឈ្មោះសត្វល្អិត ឬជំងឺ
            $table->enum('type', ['pest', 'disease'])->default('disease');
            $table->text('symptoms_kh');          // រោគសញ្ញា
            $table->text('prevention_kh');        // វិធីការពារ
            $table->text('treatment_kh');         // វិធីព្យាបាល
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('pests_diseases');
    }
};
