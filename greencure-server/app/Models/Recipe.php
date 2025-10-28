<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class Recipe extends Model
{
    use HasFactory;

    protected $fillable = [
        'title',
        'description',
        'ingredients',
        'instructions',
        'image',
        'prep_time_minutes',
        'cook_time_minutes',
        'servings',
        'difficulty_level',
        'tags',
        'nutrition_info',
        'is_published',
        'views_count',
    ];

    protected $casts = [
        'tags' => 'array',
        'nutrition_info' => 'array',
        'is_published' => 'boolean',
        'views_count' => 'integer',
        'prep_time_minutes' => 'integer',
        'cook_time_minutes' => 'integer',
        'servings' => 'integer',
    ];

    /**
     * Scope for published recipes
     */
    public function scopePublished($query)
    {
        return $query->where('is_published', true);
    }

    /**
     * Scope for searching recipes
     */
    public function scopeSearch($query, $search)
    {
        return $query->where(function ($q) use ($search) {
            $q->where('title', 'like', "%{$search}%")
              ->orWhere('description', 'like', "%{$search}%")
              ->orWhere('ingredients', 'like', "%{$search}%")
              ->orWhere('instructions', 'like', "%{$search}%");
        });
    }

    /**
     * Get total cooking time
     */
    public function getTotalTimeAttribute()
    {
        return ($this->prep_time_minutes ?? 0) + ($this->cook_time_minutes ?? 0);
    }

    /**
     * Increment views count
     */
    public function incrementViews()
    {
        $this->increment('views_count');
    }

    /**
     * Get the count of ingredients
     * Assumes ingredients are separated by newlines or commas
     */
    public function getIngredientsCountAttribute()
    {
        if (empty($this->ingredients)) {
            return 0;
        }

        // Split by newlines first, then by commas if no newlines
        $ingredients = preg_split('/\r\n|\r|\n/', $this->ingredients);
        
        // If only one line, try splitting by commas
        if (count($ingredients) === 1) {
            $ingredients = array_map('trim', explode(',', $this->ingredients));
        }
        
        // Filter out empty ingredients
        $ingredients = array_filter($ingredients, function($ingredient) {
            return !empty(trim($ingredient));
        });
        
        return count($ingredients);
    }

    /**
     * Get formatted ingredients list
     */
    public function getFormattedIngredientsAttribute()
    {
        if (empty($this->ingredients)) {
            return [];
        }

        // Split by newlines first, then by commas if no newlines
        $ingredients = preg_split('/\r\n|\r|\n/', $this->ingredients);
        
        // If only one line, try splitting by commas
        if (count($ingredients) === 1) {
            $ingredients = array_map('trim', explode(',', $this->ingredients));
        }
        
        // Filter out empty ingredients and trim whitespace
        $ingredients = array_filter(array_map('trim', $ingredients), function($ingredient) {
            return !empty($ingredient);
        });
        
        return array_values($ingredients);
    }
}
