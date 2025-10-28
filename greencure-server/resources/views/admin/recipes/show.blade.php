@extends('admin.layout')

@section('content')
<div class="py-12">
    <div class="max-w-7xl mx-auto sm:px-6 lg:px-8">
        <div class="bg-white overflow-hidden shadow-sm sm:rounded-lg">
            <div class="p-6 text-gray-900">
                <div class="flex justify-between items-center mb-6">
                    <h2 class="text-2xl font-bold">{{ $recipe->title }}</h2>
                    <div class="flex space-x-3">
                        <a href="{{ route('admin.recipes.edit', $recipe) }}" class="bg-yellow-500 hover:bg-yellow-700 text-white font-bold py-2 px-4 rounded">
                            Edit Recipe
                        </a>
                        <a href="{{ route('admin.recipes.index') }}" class="bg-gray-500 hover:bg-gray-700 text-white font-bold py-2 px-4 rounded">
                            Back to Recipes
                        </a>
                    </div>
                </div>

                <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
                    <div class="lg:col-span-2">
                        <div class="mb-6">
                            <h3 class="text-lg font-medium text-gray-900 mb-2">Description</h3>
                            <p class="text-gray-700">{{ $recipe->description }}</p>
                        </div>

                        <div class="mb-6">
                            <div class="flex items-center justify-between mb-2">
                                <h3 class="text-lg font-medium text-gray-900">Ingredients</h3>
                                <span class="text-sm text-gray-500 bg-gray-100 px-2 py-1 rounded-full">
                                    {{ $recipe->ingredients_count }} bahan
                                </span>
                            </div>
                            <div class="bg-gray-50 p-4 rounded-md">
                                @if($recipe->formatted_ingredients)
                                    <ul class="space-y-1">
                                        @foreach($recipe->formatted_ingredients as $ingredient)
                                            <li class="text-gray-700">• {{ $ingredient }}</li>
                                        @endforeach
                                    </ul>
                                @else
                                    <pre class="whitespace-pre-wrap text-gray-700">{{ $recipe->ingredients }}</pre>
                                @endif
                            </div>
                        </div>

                        <div class="mb-6">
                            <h3 class="text-lg font-medium text-gray-900 mb-2">Instructions</h3>
                            <div class="bg-gray-50 p-4 rounded-md">
                                <pre class="whitespace-pre-wrap text-gray-700">{{ $recipe->instructions }}</pre>
                            </div>
                        </div>
                    </div>

                    <div class="lg:col-span-1">
                        @if($recipe->image)
                        <div class="mb-6">
                            <img src="{{ asset('storage/' . $recipe->image) }}" alt="{{ $recipe->title }}" class="w-full h-64 object-cover rounded-md">
                        </div>
                        @endif

                        <div class="bg-gray-50 p-4 rounded-md">
                            <h3 class="text-lg font-medium text-gray-900 mb-4">Recipe Details</h3>
                            
                            <dl class="space-y-3">
                                <div>
                                    <dt class="text-sm font-medium text-gray-500">Difficulty</dt>
                                    <dd class="mt-1 text-sm text-gray-900">
                                        <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium 
                                            @if($recipe->difficulty_level === 'easy') bg-green-100 text-green-800
                                            @elseif($recipe->difficulty_level === 'medium') bg-yellow-100 text-yellow-800
                                            @else bg-red-100 text-red-800 @endif">
                                            {{ ucfirst($recipe->difficulty_level) }}
                                        </span>
                                    </dd>
                                </div>

                                @if($recipe->prep_time_minutes)
                                <div>
                                    <dt class="text-sm font-medium text-gray-500">Prep Time</dt>
                                    <dd class="mt-1 text-sm text-gray-900">{{ $recipe->prep_time_minutes }} minutes</dd>
                                </div>
                                @endif

                                @if($recipe->cook_time_minutes)
                                <div>
                                    <dt class="text-sm font-medium text-gray-500">Cook Time</dt>
                                    <dd class="mt-1 text-sm text-gray-900">{{ $recipe->cook_time_minutes }} minutes</dd>
                                </div>
                                @endif

                                @if($recipe->servings)
                                <div>
                                    <dt class="text-sm font-medium text-gray-500">Servings</dt>
                                    <dd class="mt-1 text-sm text-gray-900">{{ $recipe->servings }}</dd>
                                </div>
                                @endif

                                <div>
                                    <dt class="text-sm font-medium text-gray-500">Status</dt>
                                    <dd class="mt-1 text-sm text-gray-900">
                                        @if($recipe->is_published)
                                            <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
                                                Published
                                            </span>
                                        @else
                                            <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-gray-100 text-gray-800">
                                                Draft
                                            </span>
                                        @endif
                                    </dd>
                                </div>

                                <div>
                                    <dt class="text-sm font-medium text-gray-500">Created</dt>
                                    <dd class="mt-1 text-sm text-gray-900">{{ $recipe->created_at->format('M d, Y H:i') }}</dd>
                                </div>

                                <div>
                                    <dt class="text-sm font-medium text-gray-500">Updated</dt>
                                    <dd class="mt-1 text-sm text-gray-900">{{ $recipe->updated_at->format('M d, Y H:i') }}</dd>
                                </div>
                            </dl>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection
