@extends('admin.layout')

@section('content')
<div class="py-12">
    <div class="max-w-7xl mx-auto sm:px-6 lg:px-8">
        <div class="bg-white overflow-hidden shadow-sm sm:rounded-lg">
            <div class="p-6 text-gray-900">
                <h1 class="text-2xl font-bold mb-6">Admin Dashboard</h1>
                
                <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
                    <div class="bg-blue-50 p-6 rounded-lg">
                        <h3 class="text-lg font-semibold text-blue-800">Users</h3>
                        <p class="text-3xl font-bold text-blue-600">{{ \App\Models\User::count() }}</p>
                    </div>
                    
                    <div class="bg-green-50 p-6 rounded-lg">
                        <h3 class="text-lg font-semibold text-green-800">Tutorials</h3>
                        <p class="text-3xl font-bold text-green-600">{{ \App\Models\Tutorial::count() }}</p>
                    </div>
                    
                    <div class="bg-yellow-50 p-6 rounded-lg">
                        <h3 class="text-lg font-semibold text-yellow-800">Recipes</h3>
                        <p class="text-3xl font-bold text-yellow-600">{{ \App\Models\Recipe::count() }}</p>
                    </div>
                    
                    <div class="bg-purple-50 p-6 rounded-lg">
                        <h3 class="text-lg font-semibold text-purple-800">Gallery Items</h3>
                        <p class="text-3xl font-bold text-purple-600">{{ \App\Models\Gallery::count() }}</p>
                    </div>
                </div>

                <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
                    <div class="bg-white border border-gray-200 rounded-lg p-6">
                        <h3 class="text-lg font-semibold mb-4">Recent Tutorials</h3>
                        @forelse(\App\Models\Tutorial::latest()->limit(5)->get() as $tutorial)
                            <div class="flex justify-between items-center py-2 border-b border-gray-100">
                                <span class="text-sm">{{ $tutorial->title }}</span>
                                <span class="text-xs text-gray-500">{{ $tutorial->created_at->diffForHumans() }}</span>
                            </div>
                        @empty
                            <p class="text-gray-500 text-sm">No tutorials yet</p>
                        @endforelse
                    </div>

                    <div class="bg-white border border-gray-200 rounded-lg p-6">
                        <h3 class="text-lg font-semibold mb-4">Recent Recipes</h3>
                        @forelse(\App\Models\Recipe::latest()->limit(5)->get() as $recipe)
                            <div class="flex justify-between items-center py-2 border-b border-gray-100">
                                <span class="text-sm">{{ $recipe->title }}</span>
                                <span class="text-xs text-gray-500">{{ $recipe->created_at->diffForHumans() }}</span>
                            </div>
                        @empty
                            <p class="text-gray-500 text-sm">No recipes yet</p>
                        @endforelse
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection
