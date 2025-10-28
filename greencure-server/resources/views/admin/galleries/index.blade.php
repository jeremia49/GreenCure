@extends('admin.layout')

@section('content')
<div class="py-12">
    <div class="max-w-7xl mx-auto sm:px-6 lg:px-8">
        <div class="bg-white overflow-hidden shadow-sm sm:rounded-lg">
            <div class="p-6 text-gray-900">
                <div class="flex justify-between items-center mb-6">
                    <h2 class="text-2xl font-bold">Gallery Management</h2>
                    <a href="{{ route('admin.galleries.create') }}" class="bg-blue-500 hover:bg-blue-700 text-white font-bold py-2 px-4 rounded">
                        Add New Gallery Item
                    </a>
                </div>

                <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                    @forelse($galleries as $gallery)
                    <div class="bg-white border border-gray-200 rounded-lg shadow-sm overflow-hidden">
                        @if($gallery->image)
                        <img src="{{ asset('storage/' . $gallery->image) }}" alt="{{ $gallery->image_alt ?? $gallery->title }}" class="w-full h-48 object-cover">
                        @else
                        <div class="w-full h-48 bg-gray-200 flex items-center justify-center text-gray-500">
                            No image
                        </div>
                        @endif
                        <div class="p-4">
                            <h3 class="text-lg font-medium text-gray-900 mb-2">{{ $gallery->title }}</h3>
                            @if($gallery->description)
                            <p class="text-gray-600 text-sm mb-3">{{ Str::limit($gallery->description, 100) }}</p>
                            @endif
                            
                            <div class="flex items-center justify-between mb-3">
                                @if($gallery->category)
                                <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
                                    {{ $gallery->category }}
                                </span>
                                @endif
                                
                                @if($gallery->is_published)
                                    <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
                                        Published
                                    </span>
                                @else
                                    <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-gray-100 text-gray-800">
                                        Draft
                                    </span>
                                @endif
                            </div>
                            
                            <div class="flex space-x-2">
                                <a href="{{ route('admin.galleries.show', $gallery) }}" class="text-indigo-600 hover:text-indigo-900 text-sm">View</a>
                                <a href="{{ route('admin.galleries.edit', $gallery) }}" class="text-yellow-600 hover:text-yellow-900 text-sm">Edit</a>
                                <form method="POST" action="{{ route('admin.galleries.destroy', $gallery) }}" class="inline" onsubmit="return confirm('Are you sure you want to delete this gallery item?')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="text-red-600 hover:text-red-900 text-sm">Delete</button>
                                </form>
                            </div>
                        </div>
                    </div>
                    @empty
                    <div class="col-span-full text-center py-12">
                        <p class="text-gray-500">No gallery items found.</p>
                    </div>
                    @endforelse
                </div>

                <div class="mt-6">
                    {{ $galleries->links() }}
                </div>
            </div>
        </div>
    </div>
</div>
@endsection
