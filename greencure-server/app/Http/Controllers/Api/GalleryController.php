<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Gallery;
use Illuminate\Http\Request;

class GalleryController extends Controller
{
    /**
     * Display a listing of published gallery items
     */
    public function index(Request $request)
    {
        $query = Gallery::published();

        // Filter by category
        if ($request->has('category')) {
            $query->byCategory($request->category);
        }

        // Search functionality
        if ($request->has('search')) {
            $query->search($request->search);
        }

        $galleries = $query->latest()->paginate(10);

        return response()->json([
            'success' => true,
            'data' => $galleries
        ]);
    }

    /**
     * Display the specified gallery item
     */
    public function show(Gallery $gallery)
    {
        // Only show published gallery items
        if (!$gallery->is_published) {
            return response()->json([
                'success' => false,
                'message' => 'Gallery item not found'
            ], 404);
        }

        // Increment views count
        $gallery->incrementViews();

        return response()->json([
            'success' => true,
            'data' => $gallery
        ]);
    }
}
