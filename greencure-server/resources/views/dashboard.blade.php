<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">

    <title>{{ config('app.name', 'GreenCure') }} - Dashboard</title>

    <!-- Fonts -->
    <link rel="preconnect" href="https://fonts.bunny.net">
    <link href="https://fonts.bunny.net/css?family=figtree:400,500,600&display=swap" rel="stylesheet" />

    <!-- Scripts -->
    @vite(['resources/css/app.css', 'resources/js/app.js'])
</head>
<body class="font-sans antialiased bg-gray-100">
    <div class="min-h-screen">
        <!-- Navigation -->
        <nav class="bg-white shadow">
            <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
                <div class="flex justify-between h-16">
                    <div class="flex">
                        <div class="shrink-0 flex items-center">
                            <a href="{{ route('home') }}" class="text-xl font-bold text-green-600">GreenCure</a>
                        </div>
                        <div class="hidden space-x-8 sm:ml-10 sm:flex">
                            <a href="{{ route('home') }}" class="text-gray-500 hover:text-gray-700 px-3 py-2 text-sm font-medium">Home</a>
                            <a href="#tutorials" class="text-gray-500 hover:text-gray-700 px-3 py-2 text-sm font-medium">Tutorials</a>
                            <a href="#recipes" class="text-gray-500 hover:text-gray-700 px-3 py-2 text-sm font-medium">Recipes</a>
                            <a href="#gallery" class="text-gray-500 hover:text-gray-700 px-3 py-2 text-sm font-medium">Gallery</a>
                        </div>
                    </div>
                    <div class="flex items-center space-x-4">
                        <span class="text-gray-700">Welcome, {{ Auth::user()->name }}!</span>
                        <a href="{{ route('admin.dashboard') }}" class="bg-green-600 text-white px-4 py-2 rounded-md text-sm font-medium hover:bg-green-700">Admin Panel</a>
                        <form method="POST" action="{{ route('logout') }}">
                            @csrf
                            <button type="submit" class="text-gray-500 hover:text-gray-700 px-3 py-2 rounded-md text-sm font-medium">
                                Logout
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        </nav>

        <!-- Dashboard Content -->
        <div class="py-12">
            <div class="max-w-7xl mx-auto sm:px-6 lg:px-8">
                <div class="bg-white overflow-hidden shadow-sm sm:rounded-lg">
                    <div class="p-6 text-gray-900">
                        <h1 class="text-3xl font-bold mb-6">Welcome to Your Dashboard</h1>
                        
                        <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
                            <div class="bg-blue-50 p-6 rounded-lg">
                                <h3 class="text-lg font-semibold text-blue-800 mb-2">Latest Tutorials</h3>
                                <p class="text-3xl font-bold text-blue-600">{{ \App\Models\Tutorial::published()->count() }}</p>
                                <p class="text-sm text-blue-500">Available tutorials</p>
                            </div>
                            
                            <div class="bg-green-50 p-6 rounded-lg">
                                <h3 class="text-lg font-semibold text-green-800 mb-2">Healthy Recipes</h3>
                                <p class="text-3xl font-bold text-green-600">{{ \App\Models\Recipe::published()->count() }}</p>
                                <p class="text-sm text-green-500">Delicious recipes</p>
                            </div>
                            
                            <div class="bg-purple-50 p-6 rounded-lg">
                                <h3 class="text-lg font-semibold text-purple-800 mb-2">Gallery Items</h3>
                                <p class="text-3xl font-bold text-purple-600">{{ \App\Models\Gallery::published()->count() }}</p>
                                <p class="text-sm text-purple-500">Inspirational content</p>
                            </div>
                        </div>

                        <div class="grid grid-cols-1 lg:grid-cols-2 gap-8">
                            <div>
                                <h3 class="text-xl font-semibold mb-4">Featured Tutorials</h3>
                                <div class="space-y-4">
                                    @forelse(\App\Models\Tutorial::published()->latest()->limit(3)->get() as $tutorial)
                                        <div class="border border-gray-200 rounded-lg p-4 hover:shadow-md transition duration-300">
                                            <h4 class="font-semibold text-gray-900">{{ $tutorial->title }}</h4>
                                            <p class="text-sm text-gray-600 mt-1">{{ Str::limit($tutorial->description, 80) }}</p>
                                            <div class="flex items-center justify-between mt-2">
                                                <span class="text-xs text-gray-500">{{ $tutorial->difficulty_level }}</span>
                                                <span class="text-xs text-gray-500">{{ $tutorial->views_count }} views</span>
                                            </div>
                                        </div>
                                    @empty
                                        <p class="text-gray-500">No tutorials available yet.</p>
                                    @endforelse
                                </div>
                            </div>

                            <div>
                                <h3 class="text-xl font-semibold mb-4">Featured Recipes</h3>
                                <div class="space-y-4">
                                    @forelse(\App\Models\Recipe::published()->latest()->limit(3)->get() as $recipe)
                                        <div class="border border-gray-200 rounded-lg p-4 hover:shadow-md transition duration-300">
                                            <h4 class="font-semibold text-gray-900">{{ $recipe->title }}</h4>
                                            <p class="text-sm text-gray-600 mt-1">{{ Str::limit($recipe->description, 80) }}</p>
                                            <div class="flex items-center justify-between mt-2">
                                                <div class="flex items-center space-x-2">
                                                    <span class="text-xs text-gray-500">{{ $recipe->difficulty_level }}</span>
                                                    <span class="text-xs text-blue-600 bg-blue-100 px-2 py-1 rounded-full">{{ $recipe->ingredients_count }} bahan</span>
                                                </div>
                                                <span class="text-xs text-gray-500">{{ $recipe->views_count }} views</span>
                                            </div>
                                        </div>
                                    @empty
                                        <p class="text-gray-500">No recipes available yet.</p>
                                    @endforelse
                                </div>
                            </div>
                        </div>

                        <div class="mt-8 text-center">
                            <a href="{{ route('home') }}" class="bg-green-600 text-white px-6 py-3 rounded-lg font-semibold hover:bg-green-700 transition duration-300">
                                Explore All Content
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
