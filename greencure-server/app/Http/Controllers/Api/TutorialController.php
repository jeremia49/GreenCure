<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Tutorial;
use Illuminate\Http\Request;

class TutorialController extends Controller
{
    /**
     * Display a listing of published tutorials
     */
    public function index(Request $request)
    {
        $query = Tutorial::published();

        // Filter by difficulty level
        if ($request->has('difficulty')) {
            $query->where('difficulty_level', $request->difficulty);
        }

        // Search functionality
        if ($request->has('search')) {
            $query->search($request->search);
        }

        $tutorials = $query->latest()->paginate(10);

        return response()->json([
            'success' => true,
            'data' => $tutorials
        ]);
    }

    /**
     * Display the specified tutorial
     */
    public function show(Tutorial $tutorial)
    {
        // Only show published tutorials
        if (!$tutorial->is_published) {
            return response()->json([
                'success' => false,
                'message' => 'Tutorial not found'
            ], 404);
        }

        // Increment views count
        $tutorial->incrementViews();

        return response()->json([
            'success' => true,
            'data' => $tutorial
        ]);
    }
}
