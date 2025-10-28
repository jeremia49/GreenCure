<?php

use Illuminate\Support\Facades\Route;
use Laravel\Fortify\Features;
use Livewire\Volt\Volt;

Route::get('/', function () {
    return view('landing');
})->name('home');

// All web routes now require admin access
Route::middleware(['auth', 'admin'])->group(function () {
    Route::view('dashboard', 'dashboard')
        ->name('dashboard');

    Route::redirect('settings', 'settings/profile');

    Volt::route('settings/profile', 'settings.profile')->name('profile.edit');
    Volt::route('settings/password', 'settings.password')->name('password.edit');
    Volt::route('settings/appearance', 'settings.appearance')->name('appearance.edit');

    Volt::route('settings/two-factor', 'settings.two-factor')
        ->middleware(
            when(
                Features::canManageTwoFactorAuthentication()
                    && Features::optionEnabled(Features::twoFactorAuthentication(), 'confirmPassword'),
                ['password.confirm'],
                [],
            ),
        )
        ->name('two-factor.show');

    // Admin routes
    Route::prefix('admin')->group(function () {
        // Admin dashboard
        Route::get('/', function () {
            return view('admin.dashboard');
        })->name('admin.dashboard');
        
        // User management
        Route::resource('users', App\Http\Controllers\Admin\UserController::class)
            ->names('admin.users');
        
        // Content management
        Route::resource('tutorials', App\Http\Controllers\Admin\TutorialController::class)
            ->names('admin.tutorials');
        Route::resource('recipes', App\Http\Controllers\Admin\RecipeController::class)
            ->names('admin.recipes');
        Route::resource('galleries', App\Http\Controllers\Admin\GalleryController::class)
            ->names('admin.galleries');
    });
});

require __DIR__.'/auth.php';
