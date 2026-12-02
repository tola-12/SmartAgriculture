<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CropController;
use Illuminate\Support\Facades\Route;

// Public Routes (មិនបាច់ Login ក៏មើលព័ត៌មានដំណាំបាន)
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::get('/crops', [CropController::class, 'index']);
Route::get('/crops/{id}', [CropController::class, 'show']);

// Protected Routes (ទាល់តែមាន Token ទើបប្រើបាន)
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::post('/crops', [CropController::class, 'store']);
    Route::put('/crops/{id}', [CropController::class, 'update']);
    Route::delete('/crops/{id}', [CropController::class, 'destroy']);
});
