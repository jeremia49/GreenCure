<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">

    <title>{{ config('app.name', 'GreenCure') }} - Your Wellness Journey Starts Here</title>
    <meta name="description" content="Discover healthy recipes, wellness tutorials, and inspiring gallery content to transform your lifestyle with GreenCure.">

    <!-- Fonts -->
    <link rel="preconnect" href="https://fonts.bunny.net">
    <link href="https://fonts.bunny.net/css?family=figtree:400,500,600,700&display=swap" rel="stylesheet" />

    <!-- Scripts -->
    @vite(['resources/css/app.css', 'resources/js/app.js'])
</head>
<body class="font-sans antialiased bg-white">
    <!-- Navigation -->
    <nav class="bg-white shadow-lg sticky top-0 z-50">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="flex justify-between h-16">
                <div class="flex items-center">
                    <div class="flex-shrink-0">
                        <h1 class="text-2xl font-bold text-green-600">GreenCure</h1>
                    </div>
                    <div class="hidden md:ml-10 md:flex md:space-x-8">
                        <a href="#tutorials" class="text-gray-900 hover:text-green-600 px-3 py-2 text-sm font-medium">Tutorials</a>
                        <a href="#recipes" class="text-gray-900 hover:text-green-600 px-3 py-2 text-sm font-medium">Recipes</a>
                        <a href="#gallery" class="text-gray-900 hover:text-green-600 px-3 py-2 text-sm font-medium">Gallery</a>
                        <a href="#about" class="text-gray-900 hover:text-green-600 px-3 py-2 text-sm font-medium">About</a>
                    </div>
                </div>
                <div class="flex items-center space-x-4">
                    @auth
                        @if(Auth::user()->is_admin ?? false)
                            <a href="{{ route('admin.dashboard') }}" class="bg-green-600 text-white px-4 py-2 rounded-md text-sm font-medium hover:bg-green-700">Admin Panel</a>
                        @endif
                        <form method="POST" action="{{ route('logout') }}">
                            @csrf
                            <button type="submit" class="text-gray-700 hover:text-green-600 px-3 py-2 text-sm font-medium">Logout</button>
                        </form>
                    @else
                        <a href="{{ route('login') }}" class="bg-green-600 text-white px-4 py-2 rounded-md text-sm font-medium hover:bg-green-700">Admin Login</a>
                    @endauth
                </div>
            </div>
        </div>
    </nav>

    <!-- Hero Section -->
    <section class="relative bg-gradient-to-br from-green-50 to-green-100 py-20">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="text-center">
                <h1 class="text-4xl md:text-6xl font-bold text-gray-900 mb-6">
                    Transform Your Life with
                    <span class="text-green-600">GreenCure</span>
                </h1>
                <p class="text-xl text-gray-600 mb-8 max-w-3xl mx-auto">
                    Discover healthy recipes, wellness tutorials, and inspiring content to help you live your best life. 
                    Start your wellness journey today.
                </p>
                <div class="flex flex-col sm:flex-row gap-4 justify-center">
                    @auth
                        @if(Auth::user()->is_admin ?? false)
                            <a href="{{ route('admin.dashboard') }}" class="bg-green-600 text-white px-8 py-4 rounded-lg text-lg font-semibold hover:bg-green-700 transition duration-300">
                                Admin Panel
                            </a>
                        @endif
                    @else
                        <a href="{{ route('login') }}" class="bg-green-600 text-white px-8 py-4 rounded-lg text-lg font-semibold hover:bg-green-700 transition duration-300">
                            Admin Login
                        </a>
                    @endauth
                    <a href="#tutorials" class="border-2 border-green-600 text-green-600 px-8 py-4 rounded-lg text-lg font-semibold hover:bg-green-600 hover:text-white transition duration-300">
                        Explore Content
                    </a>
                </div>
            </div>
        </div>
    </section>

    <!-- Featured Tutorials Section -->
    <section id="tutorials" class="py-16 bg-white">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="text-center mb-12">
                <h2 class="text-3xl font-bold text-gray-900 mb-4">Wellness Tutorials</h2>
                <p class="text-lg text-gray-600">Learn from our expert tutorials and transform your lifestyle</p>
            </div>
            
            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
                @forelse(\App\Models\Tutorial::published()->latest()->limit(6)->get() as $tutorial)
                    <div class="bg-white rounded-lg shadow-lg overflow-hidden hover:shadow-xl transition duration-300">
                        @if($tutorial->image)
                            <img src="{{ asset('storage/' . $tutorial->image) }}" alt="{{ $tutorial->title }}" class="w-full h-48 object-cover">
                        @endif
                        <div class="p-6">
                            <div class="flex items-center justify-between mb-2">
                                <span class="bg-green-100 text-green-800 text-xs px-2 py-1 rounded-full">
                                    {{ ucfirst($tutorial->difficulty_level) }}
                                </span>
                                @if($tutorial->duration_minutes)
                                    <span class="text-sm text-gray-500">{{ $tutorial->duration_minutes }} min</span>
                                @endif
                            </div>
                            <h3 class="text-xl font-semibold text-gray-900 mb-2">{{ $tutorial->title }}</h3>
                            <p class="text-gray-600 mb-4">{{ Str::limit($tutorial->description, 100) }}</p>
                            <div class="flex items-center justify-between">
                                <span class="text-sm text-gray-500">{{ $tutorial->views_count }} views</span>
                                <a href="/api/v1/tutorials/{{ $tutorial->id }}" class="text-green-600 hover:text-green-800 font-medium">Read More →</a>
                            </div>
                        </div>
                    </div>
                @empty
                    <div class="col-span-full text-center py-12">
                        <p class="text-gray-500 text-lg">No tutorials available yet. Check back soon!</p>
                    </div>
                @endforelse
            </div>
        </div>
    </section>

    <!-- Featured Recipes Section -->
    <section id="recipes" class="py-16 bg-gray-50">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="text-center mb-12">
                <h2 class="text-3xl font-bold text-gray-900 mb-4">Healthy Recipes</h2>
                <p class="text-lg text-gray-600">Delicious and nutritious recipes for every meal</p>
            </div>
            
            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
                @forelse(\App\Models\Recipe::published()->latest()->limit(6)->get() as $recipe)
                    <div class="bg-white rounded-lg shadow-lg overflow-hidden hover:shadow-xl transition duration-300">
                        @if($recipe->image)
                            <img src="{{ asset('storage/' . $recipe->image) }}" alt="{{ $recipe->title }}" class="w-full h-48 object-cover">
                        @endif
                        <div class="p-6">
                            <div class="flex items-center justify-between mb-2">
                                <div class="flex items-center space-x-2">
                                    <span class="bg-blue-100 text-blue-800 text-xs px-2 py-1 rounded-full">
                                        {{ ucfirst($recipe->difficulty_level) }}
                                    </span>
                                    <span class="bg-green-100 text-green-800 text-xs px-2 py-1 rounded-full">
                                        {{ $recipe->ingredients_count }} bahan
                                    </span>
                                </div>
                                @if($recipe->total_time)
                                    <span class="text-sm text-gray-500">{{ $recipe->total_time }} min</span>
                                @endif
                            </div>
                            <h3 class="text-xl font-semibold text-gray-900 mb-2">{{ $recipe->title }}</h3>
                            <p class="text-gray-600 mb-4">{{ Str::limit($recipe->description, 100) }}</p>
                            <div class="flex items-center justify-between">
                                <span class="text-sm text-gray-500">{{ $recipe->views_count }} views</span>
                                <a href="/api/v1/recipes/{{ $recipe->id }}" class="text-green-600 hover:text-green-800 font-medium">View Recipe →</a>
                            </div>
                        </div>
                    </div>
                @empty
                    <div class="col-span-full text-center py-12">
                        <p class="text-gray-500 text-lg">No recipes available yet. Check back soon!</p>
                    </div>
                @endforelse
            </div>
        </div>
    </section>

    <!-- Gallery Section -->
    <section id="gallery" class="py-16 bg-white">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="text-center mb-12">
                <h2 class="text-3xl font-bold text-gray-900 mb-4">Inspiration Gallery</h2>
                <p class="text-lg text-gray-600">Visual inspiration for your wellness journey</p>
            </div>
            
            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
                @forelse(\App\Models\Gallery::published()->latest()->limit(8)->get() as $gallery)
                    <div class="bg-white rounded-lg shadow-lg overflow-hidden hover:shadow-xl transition duration-300">
                        <img src="{{ asset('storage/' . $gallery->image) }}" alt="{{ $gallery->title }}" class="w-full h-48 object-cover">
                        <div class="p-4">
                            <h3 class="text-lg font-semibold text-gray-900 mb-1">{{ $gallery->title }}</h3>
                            @if($gallery->category)
                                <span class="bg-purple-100 text-purple-800 text-xs px-2 py-1 rounded-full">{{ $gallery->category }}</span>
                            @endif
                        </div>
                    </div>
                @empty
                    <div class="col-span-full text-center py-12">
                        <p class="text-gray-500 text-lg">No gallery items available yet. Check back soon!</p>
                    </div>
                @endforelse
            </div>
        </div>
    </section>

    <!-- About Section -->
    <section id="about" class="py-16 bg-green-50">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="text-center">
                <h2 class="text-3xl font-bold text-gray-900 mb-4">About GreenCure</h2>
                <p class="text-lg text-gray-600 max-w-3xl mx-auto mb-8">
                    GreenCure is your comprehensive wellness platform, offering curated tutorials, 
                    healthy recipes, and inspiring content to help you achieve your health and wellness goals. 
                    Our mission is to make healthy living accessible, enjoyable, and sustainable for everyone.
                </p>
                <div class="grid grid-cols-1 md:grid-cols-3 gap-8 mt-12">
                    <div class="text-center">
                        <div class="bg-green-100 w-16 h-16 rounded-full flex items-center justify-center mx-auto mb-4">
                            <svg class="w-8 h-8 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253"></path>
                            </svg>
                        </div>
                        <h3 class="text-xl font-semibold text-gray-900 mb-2">Expert Tutorials</h3>
                        <p class="text-gray-600">Learn from wellness experts with step-by-step guides</p>
                    </div>
                    <div class="text-center">
                        <div class="bg-green-100 w-16 h-16 rounded-full flex items-center justify-center mx-auto mb-4">
                            <svg class="w-8 h-8 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 7v10a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2H5a2 2 0 00-2-2z"></path>
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 5a2 2 0 012-2h4a2 2 0 012 2v6H8V5z"></path>
                            </svg>
                        </div>
                        <h3 class="text-xl font-semibold text-gray-900 mb-2">Healthy Recipes</h3>
                        <p class="text-gray-600">Discover delicious, nutritious recipes for every meal</p>
                    </div>
                    <div class="text-center">
                        <div class="bg-green-100 w-16 h-16 rounded-full flex items-center justify-center mx-auto mb-4">
                            <svg class="w-8 h-8 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4.318 6.318a4.5 4.5 0 000 6.364L12 20.364l7.682-7.682a4.5 4.5 0 00-6.364-6.364L12 7.636l-1.318-1.318a4.5 4.5 0 00-6.364 0z"></path>
                            </svg>
                        </div>
                        <h3 class="text-xl font-semibold text-gray-900 mb-2">Inspiration Gallery</h3>
                        <p class="text-gray-600">Visual inspiration to motivate your wellness journey</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- CTA Section -->
    <section class="py-16 bg-green-600">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 text-center">
            <h2 class="text-3xl font-bold text-white mb-4">Ready to Start Your Wellness Journey?</h2>
            <p class="text-xl text-green-100 mb-8">Download our mobile app to access all content and features</p>
            <div class="flex flex-col sm:flex-row gap-4 justify-center">
                <a href="#" class="bg-white text-green-600 px-8 py-4 rounded-lg text-lg font-semibold hover:bg-gray-100 transition duration-300">
                    Download App
                </a>
                @auth
                    @if(Auth::user()->is_admin ?? false)
                        <a href="{{ route('admin.dashboard') }}" class="border-2 border-white text-white px-8 py-4 rounded-lg text-lg font-semibold hover:bg-white hover:text-green-600 transition duration-300">
                            Admin Panel
                        </a>
                    @endif
                @else
                    <a href="{{ route('login') }}" class="border-2 border-white text-white px-8 py-4 rounded-lg text-lg font-semibold hover:bg-white hover:text-green-600 transition duration-300">
                        Admin Login
                    </a>
                @endauth
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer class="bg-gray-900 text-white py-12">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="grid grid-cols-1 md:grid-cols-4 gap-8">
                <div>
                    <h3 class="text-2xl font-bold text-green-400 mb-4">GreenCure</h3>
                    <p class="text-gray-300">Your comprehensive wellness platform for a healthier, happier life.</p>
                </div>
                <div>
                    <h4 class="text-lg font-semibold mb-4">Content</h4>
                    <ul class="space-y-2">
                        <li><a href="#tutorials" class="text-gray-300 hover:text-white">Tutorials</a></li>
                        <li><a href="#recipes" class="text-gray-300 hover:text-white">Recipes</a></li>
                        <li><a href="#gallery" class="text-gray-300 hover:text-white">Gallery</a></li>
                    </ul>
                </div>
                <div>
                    <h4 class="text-lg font-semibold mb-4">Account</h4>
                    <ul class="space-y-2">
                        @auth
                            @if(Auth::user()->is_admin ?? false)
                                <li><a href="{{ route('admin.dashboard') }}" class="text-gray-300 hover:text-white">Admin Panel</a></li>
                            @endif
                        @else
                            <li><a href="{{ route('login') }}" class="text-gray-300 hover:text-white">Admin Login</a></li>
                        @endauth
                        <li><a href="#" class="text-gray-300 hover:text-white">Download App</a></li>
                    </ul>
                </div>
                <div>
                    <h4 class="text-lg font-semibold mb-4">Connect</h4>
                    <p class="text-gray-300">Follow us for daily wellness tips and inspiration.</p>
                </div>
            </div>
            <div class="border-t border-gray-800 mt-8 pt-8 text-center">
                <p class="text-gray-400">&copy; {{ date('Y') }} GreenCure. All rights reserved.</p>
            </div>
        </div>
    </footer>

    <!-- Smooth scrolling script -->
    <script>
        document.querySelectorAll('a[href^="#"]').forEach(anchor => {
            anchor.addEventListener('click', function (e) {
                e.preventDefault();
                const target = document.querySelector(this.getAttribute('href'));
                if (target) {
                    target.scrollIntoView({
                        behavior: 'smooth',
                        block: 'start'
                    });
                }
            });
        });
    </script>
</body>
</html>
