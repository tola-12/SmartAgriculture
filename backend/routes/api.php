<?php

use App\Http\Controllers\Api\AdminUserController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CropController;
use App\Http\Controllers\Api\CultivationGuideController;
use App\Http\Controllers\Api\PestDiseaseController;
use Illuminate\Support\Facades\Route;

use App\Http\Controllers\Api\SeedBatchController;

// Public Routes (មិនបាច់ Login ក៏មើលព័ត៌មានដំណាំបាន)
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::get('/crops', [CropController::class, 'index']);
Route::get('/crops/{id}', [CropController::class, 'show']);

Route::get('/batches/verify/{batchCode}', [SeedBatchController::class, 'verify']);

// Protected Routes (ទាល់តែមាន Token ទើបប្រើបាន)
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
});

// Admin Routes (ទាល់តែមាន Token និងតួនាទីជា Admin)
Route::middleware(['auth:sanctum', 'admin'])->group(function () {
    Route::post('/crops', [CropController::class, 'store']);
    Route::put('/crops/{id}', [CropController::class, 'update']);
    Route::delete('/crops/{id}', [CropController::class, 'destroy']);

    Route::post('/crops/{cropId}/guides', [CultivationGuideController::class, 'store']);
    Route::put('/guides/{id}', [CultivationGuideController::class, 'update']);
    Route::delete('/guides/{id}', [CultivationGuideController::class, 'destroy']);

    Route::post('/crops/{cropId}/pests', [PestDiseaseController::class, 'store']);
    Route::put('/pests/{id}', [PestDiseaseController::class, 'update']);
    Route::delete('/pests/{id}', [PestDiseaseController::class, 'destroy']);

    Route::get('/admin/users', [AdminUserController::class, 'index']);
    Route::patch('/admin/users/{id}/role', [AdminUserController::class, 'updateRole']);

    Route::get('/admin/batches', [SeedBatchController::class, 'index']);
    Route::post('/admin/batches', [SeedBatchController::class, 'store']);
    Route::delete('/admin/batches/{id}', [SeedBatchController::class, 'destroy']);
    

    Route::post('/crops/upload-image', [CropController::class, 'uploadImage']);
});
