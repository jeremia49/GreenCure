@extends('admin.layout')

@section('content')
<div class="py-12">
    <div class="max-w-7xl mx-auto sm:px-6 lg:px-8">
        <div class="bg-white overflow-hidden shadow-sm sm:rounded-lg">
            <div class="p-6 text-gray-900">
                <div class="flex justify-between items-center mb-6">
                    <h1 class="text-2xl font-bold">{{ $tutorial->title }}</h1>
                    <div class="space-x-2">
                        <a href="{{ route('admin.tutorials.edit', $tutorial) }}" class="bg-yellow-500 hover:bg-yellow-700 text-white font-bold py-2 px-4 rounded">
                            Edit
                        </a>
                        <a href="{{ route('admin.tutorials.index') }}" class="bg-gray-500 hover:bg-gray-700 text-white font-bold py-2 px-4 rounded">
                            Back to Tutorials
                        </a>
                    </div>
                </div>

                <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
                    <div class="lg:col-span-2">
                        @if($tutorial->image)
                            <img src="{{ asset('storage/' . $tutorial->image) }}" alt="{{ $tutorial->title }}" class="w-full h-64 object-cover rounded-lg mb-6">
                        @endif

                        <div class="prose max-w-none">
                            <h3 class="text-lg font-semibold mb-2">Description</h3>
                            <p class="text-gray-700 mb-6">{{ $tutorial->description }}</p>

                            <h3 class="text-lg font-semibold mb-2">Content</h3>
                            <div class="text-gray-700 whitespace-pre-wrap">{{ $tutorial->content }}</div>
                        </div>
                    </div>

                    <div class="space-y-6">
                        <div class="bg-gray-50 p-4 rounded-lg">
                            <h3 class="font-semibold mb-3">Tutorial Details</h3>
                            <div class="space-y-2 text-sm">
                                <div class="flex justify-between">
                                    <span class="text-gray-600">Status:</span>
                                    <span class="font-medium {{ $tutorial->is_published ? 'text-green-600' : 'text-gray-600' }}">
                                        {{ $tutorial->is_published ? 'Published' : 'Draft' }}
                                    </span>
                                </div>
                                <div class="flex justify-between">
                                    <span class="text-gray-600">Difficulty:</span>
                                    <span class="font-medium">{{ ucfirst($tutorial->difficulty_level) }}</span>
                                </div>
                                @if($tutorial->duration_minutes)
                                    <div class="flex justify-between">
                                        <span class="text-gray-600">Duration:</span>
                                        <span class="font-medium">{{ $tutorial->duration_minutes }} minutes</span>
                                    </div>
                                @endif
                                <div class="flex justify-between">
                                    <span class="text-gray-600">Views:</span>
                                    <span class="font-medium">{{ $tutorial->views_count }}</span>
                                </div>
                                <div class="flex justify-between">
                                    <span class="text-gray-600">Created:</span>
                                    <span class="font-medium">{{ $tutorial->created_at->format('M d, Y') }}</span>
                                </div>
                            </div>
                        </div>

                        @if($tutorial->video_url)
                            <div class="bg-gray-50 p-4 rounded-lg">
                                <h3 class="font-semibold mb-3">Video</h3>
                                <a href="{{ $tutorial->video_url }}" target="_blank" class="text-blue-600 hover:text-blue-800 text-sm">
                                    Watch Video →
                                </a>
                            </div>
                        @endif

                        @if($tutorial->tags && count($tutorial->tags) > 0)
                            <div class="bg-gray-50 p-4 rounded-lg">
                                <h3 class="font-semibold mb-3">Tags</h3>
                                <div class="flex flex-wrap gap-2">
                                    @foreach($tutorial->tags as $tag)
                                        <span class="bg-blue-100 text-blue-800 text-xs px-2 py-1 rounded-full">{{ $tag }}</span>
                                    @endforeach
                                </div>
                            </div>
                        @endif
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection
