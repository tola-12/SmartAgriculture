<?php

use App\Http\Controllers\Web\AdminWebController;
use Illuminate\Support\Facades\Route;

Route::get('/', fn () => redirect()->route('admin.login'));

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
    Route::delete('/batches/{id}', [AdminWebController::class, 'destroyBatch'])->name('batches.destroy');
});
