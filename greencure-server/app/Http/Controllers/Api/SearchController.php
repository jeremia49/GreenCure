<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Tutorial;
use App\Models\Recipe;
use App\Models\Gallery;
use Illuminate\Http\Request;

class SearchController extends Controller
{
    /**
     * Search across all content types
     */
    public function search(Request $request)
    {
        $search = $request->get('q', '');
        
        if (empty($search)) {
            return response()->json([
                'success' => true,
                'data' => [
                    'tutorials' => [],
                    'recipes' => [],
                    'galleries' => []
                ]
            ]);
        }

        $tutorials = Tutorial::published()->search($search)->limit(10)->get();
        $recipes = Recipe::published()->search($search)->limit(10)->get();
        $galleries = Gallery::published()->search($search)->limit(10)->get();

        return response()->json([
            'success' => true,
            'data' => [
                'tutorials' => $tutorials,
                'recipes' => $recipes,
                'galleries' => $galleries,
                'total_results' => $tutorials->count() + $recipes->count() + $galleries->count()
            ]
        ]);
    }
}
