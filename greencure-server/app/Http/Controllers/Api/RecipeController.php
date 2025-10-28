<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Recipe;
use Illuminate\Http\Request;

class RecipeController extends Controller
{
    /**
     * Display a listing of published recipes
     */
    public function index(Request $request)
    {
        $query = Recipe::published();

        // Filter by difficulty level
        if ($request->has('difficulty')) {
            $query->where('difficulty_level', $request->difficulty);
        }

        // Filter by cooking time
        if ($request->has('max_time')) {
            $query->whereRaw('(prep_time_minutes + cook_time_minutes) <= ?', [$request->max_time]);
        }

        // Search functionality
        if ($request->has('search')) {
            $query->search($request->search);
        }

        $recipes = $query->latest()->paginate(10);

        // Add ingredient count to each recipe
        $recipes->getCollection()->transform(function ($recipe) {
            $recipe->ingredients_count = $recipe->ingredients_count;
            $recipe->formatted_ingredients = $recipe->formatted_ingredients;
            return $recipe;
        });

        return response()->json([
            'success' => true,
            'data' => $recipes
        ]);
    }

    /**
     * Display the specified recipe
     */
    public function show(Recipe $recipe)
    {
        // Only show published recipes
        if (!$recipe->is_published) {
            return response()->json([
                'success' => false,
                'message' => 'Recipe not found'
            ], 404);
        }

        // Increment views count
        $recipe->incrementViews();

        // Add ingredient count and formatted ingredients
        $recipe->ingredients_count = $recipe->ingredients_count;
        $recipe->formatted_ingredients = $recipe->formatted_ingredients;

        return response()->json([
            'success' => true,
            'data' => $recipe
        ]);
    }
}
