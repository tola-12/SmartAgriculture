<?php

use App\Http\Controllers\Web\AdminWebController;
use App\Http\Controllers\Web\PublicWebController;
use Illuminate\Support\Facades\Route;

// Public & Farmer Laptop Web Portal
Route::get('/', [PublicWebController::class, 'index'])->name('public.home');
Route::get('/crops/{id}', [PublicWebController::class, 'showCrop'])->name('public.crops.show');
Route::get('/verify-seed', [PublicWebController::class, 'verifySeed'])->name('public.verify');
Route::get('/my-farm', [PublicWebController::class, 'myFarm'])->name('public.my_farm');

Route::get('/login', [PublicWebController::class, 'showUserLogin'])->name('login');
Route::post('/login', [PublicWebController::class, 'userLogin'])->name('public.login.post');
Route::post('/register', [PublicWebController::class, 'userRegister'])->name('public.register.post');

// Admin Web Portal
Route::get('/admin/login', [AdminWebController::class, 'showLogin'])->name('admin.login');
Route::post('/admin/login', [AdminWebController::class, 'login'])->name('admin.login.post');

Route::middleware(['auth'])->prefix('admin')->name('admin.')->group(function () {
    Route::post('/logout', [AdminWebController::class, 'logout'])->name('logout');
    Route::get('/dashboard', [AdminWebController::class, 'dashboard'])->name('dashboard');

    Route::post('/crops', [AdminWebController::class, 'storeCrop'])->name('crops.store');
    Route::get('/crops/{id}/manage', [AdminWebController::class, 'manageCrop'])->name('crops.manage');
    Route::put('/crops/{id}', [AdminWebController::class, 'updateCrop'])->name('crops.update');
    Route::delete('/crops/{id}', [AdminWebController::class, 'destroyCrop'])->name('crops.destroy');

    Route::post('/crops/{cropId}/guides', [AdminWebController::class, 'storeGuide'])->name('guides.store');
    Route::delete('/guides/{id}', [AdminWebController::class, 'destroyGuide'])->name('guides.destroy');

    Route::post('/crops/{cropId}/pests', [AdminWebController::class, 'storePest'])->name('pests.store');
    Route::delete('/pests/{id}', [AdminWebController::class, 'destroyPest'])->name('pests.destroy');

    Route::get('/batches', [AdminWebController::class, 'batches'])->name('batches.index');
    Route::post('/batches', [AdminWebController::class, 'storeBatch'])->name('batches.store');
    Route::patch('/batches/{id}/toggle', [AdminWebController::class, 'toggleBatchStatus'])->name('batches.toggle');
    Route::delete('/batches/{id}', [AdminWebController::class, 'destroyBatch'])->name('batches.destroy');

    Route::get('/users', [AdminWebController::class, 'users'])->name('users.index');
    Route::post('/users', [AdminWebController::class, 'storeUser'])->name('users.store');
    Route::patch('/users/{id}/role', [AdminWebController::class, 'toggleUserRole'])->name('users.role');

    Route::get('/reports', [AdminWebController::class, 'reports'])->name('reports.index');
    Route::get('/reports/export-batches', [AdminWebController::class, 'exportBatchesCsv'])->name('reports.export_batches');
});
