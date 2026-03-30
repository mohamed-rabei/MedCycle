<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\OrderController;

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/orders', [OrderController::class, 'index']);
    Route::post('/orders', [OrderController::class, 'store']);
    Route::post('/orders/{id}/claim', [OrderController::class, 'claim']);
    Route::post('/orders/{id}/complete', [OrderController::class, 'complete']);

    Route::get('/profile', [\App\Http\Controllers\Api\ProfileController::class, 'index']);
    Route::get('/points', [\App\Http\Controllers\Api\ProfileController::class, 'points']);
});
