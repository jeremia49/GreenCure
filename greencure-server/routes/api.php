<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\TutorialController;
use App\Http\Controllers\Api\RecipeController;
use App\Http\Controllers\Api\GalleryController;
use App\Http\Controllers\Api\SearchController;
use App\Http\Controllers\Api\DeepSeekController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "api" middleware group. Make something great!
|
*/

// Public API routes (no authentication required)
Route::prefix('v1')->group(function () {
    // Authentication routes
    Route::post('register', [AuthController::class, 'register']);
    Route::post('login', [AuthController::class, 'login']);
    Route::post('forgot-password', [AuthController::class, 'forgotPassword']);
    Route::post('reset-password', [AuthController::class, 'resetPassword']);
    
    // Public content routes
    Route::get('tutorials', [TutorialController::class, 'index']);
    Route::get('tutorials/{tutorial}', [TutorialController::class, 'show']);
    Route::get('recipes', [RecipeController::class, 'index']);
    Route::get('recipes/{recipe}', [RecipeController::class, 'show']);
    Route::get('galleries', [GalleryController::class, 'index']);
    Route::get('galleries/{gallery}', [GalleryController::class, 'show']);
    Route::get('search', [SearchController::class, 'search']);
    
    // DeepSeek AI Chat API routes
    Route::prefix('deepseek')->group(function () {
        Route::post('chat', [DeepSeekController::class, 'chat']);
        Route::post('stream', [DeepSeekController::class, 'streamChat']);
        Route::get('models', [DeepSeekController::class, 'models']);
        Route::get('health', [DeepSeekController::class, 'health']);
    });
});

// Protected API routes (authentication required)
Route::prefix('v1')->middleware('auth:sanctum')->group(function () {
    // User routes
    Route::get('me', [AuthController::class, 'me']);
    Route::post('logout', [AuthController::class, 'logout']);
});
