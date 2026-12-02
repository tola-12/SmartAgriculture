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
        Schema::create('crops', function (Blueprint $table) {
            $table->id();
            $table->string('name_en');               // ឈ្មោះដំណាំជាភាសាអង់គ្លេស (ឧ. Rice, Tomato)
            $table->string('name_kh');               // ឈ្មោះដំណាំជាភាសាខ្មែរ (ឧ. ស្រូវ, ប៉េងប៉ោះ)
            $table->string('scientific_name')->nullable(); // ឈ្មោះវិទ្យាសាស្ត្រ (អាចទទេបាន)
            $table->text('description_kh');          // ការពិពណ៌នាអំពីដំណាំជាភាសាខ្មែរ
            $table->string('image_url')->nullable(); // តំណភ្ជាប់រូបភាពដំណាំ
            $table->string('source_name')->default('Synthetic Sample Data'); // ប្រភពទិន្នន័យ (សម្រាប់ Thesis Data Strategy)
            $table->boolean('is_verified')->default(false); // បញ្ជាក់ថាជាទិន្នន័យផ្លូវការ ឬសាកល្បង
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('crops');
    }
};
