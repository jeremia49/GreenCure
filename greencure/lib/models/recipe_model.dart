class RecipeModel {
  final int id;
  final String title;
  final String description;
  final String ingredients;
  final String instructions;
  final String? image;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final String difficultyLevel;
  final List<String> tags;
  final NutritionInfo? nutritionInfo;
  final bool isPublished;
  final int viewsCount;
  final String createdAt;
  final String updatedAt;
  final int ingredientsCount;

  RecipeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.ingredients,
    required this.instructions,
    this.image,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.difficultyLevel,
    required this.tags,
    this.nutritionInfo,
    required this.isPublished,
    required this.viewsCount,
    required this.createdAt,
    required this.updatedAt,
    required this.ingredientsCount,
  });

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: _parseInt(json['id']),
      title: _parseString(json['title']),
      description: _parseString(json['description']),
      ingredients: _parseString(json['ingredients']),
      instructions: _parseString(json['instructions']),
      image: _parseString(json['image']),
      prepTimeMinutes: _parseInt(json['prep_time_minutes']),
      cookTimeMinutes: _parseInt(json['cook_time_minutes']),
      servings: _parseInt(json['servings']),
      difficultyLevel: _parseString(json['difficulty_level']),
      tags: _parseStringList(json['tags']),
      nutritionInfo: json['nutrition_info'] != null 
          ? NutritionInfo.fromJson(json['nutrition_info']) 
          : null,
      isPublished: _parseBool(json['is_published']),
      viewsCount: _parseInt(json['views_count']),
      createdAt: _parseString(json['created_at']),
      updatedAt: _parseString(json['updated_at']),
      ingredientsCount: _parseInt(json['ingredients_count']),
    );
  }

  /// Helper method to safely parse integer values
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  /// Helper method to safely parse string values
  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is List) return value.join(', ');
    return value.toString();
  }

  /// Helper method to safely parse boolean values
  static bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    if (value is int) return value != 0;
    return false;
  }

  /// Helper method to safely parse string list values
  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((item) => _parseString(item)).toList();
    }
    if (value is String) {
      return value.split(',').map((item) => item.trim()).where((item) => item.isNotEmpty).toList();
    }
    return [];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'ingredients': ingredients,
      'instructions': instructions,
      'image': image,
      'prep_time_minutes': prepTimeMinutes,
      'cook_time_minutes': cookTimeMinutes,
      'servings': servings,
      'difficulty_level': difficultyLevel,
      'tags': tags,
      'nutrition_info': nutritionInfo?.toJson(),
      'is_published': isPublished,
      'views_count': viewsCount,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'ingredients_count': ingredientsCount,
    };
  }

  /// Get full image URL
  String get imageUrl {
    if (image == null || image!.isEmpty) return '';
    
    // If image already has a full URL (starts with http), return as is
    if (image!.startsWith('http://') || image!.startsWith('https://')) {
      return image!;
    }
    
    // Otherwise, construct full URL with the server base URL
    return 'https://greencure.my.id/storage/${image!}';
  }

  /// Get total cooking time (prep + cook time)
  int get totalTimeMinutes => prepTimeMinutes + cookTimeMinutes;

  /// Get preparation time in minutes (alias for prepTimeMinutes)
  int get preparationTime => prepTimeMinutes;

  /// Get recipe steps from instructions (split by newlines)
  List<String> get steps {
    return instructions
        .split('\n')
        .where((step) => step.trim().isNotEmpty)
        .map((step) => step.trim())
        .toList();
  }

  /// Get difficulty level display name
  String get difficultyDisplayName {
    switch (difficultyLevel.toLowerCase()) {
      case 'beginner':
        return 'Pemula';
      case 'intermediate':
        return 'Menengah';
      case 'advanced':
        return 'Lanjutan';
      default:
        return 'Pemula';
    }
  }

  /// Get ingredients count from raw ingredients string
  int get ingredientsCountFromString {
    if (ingredients.isEmpty) return 0;
    
    // Split by common separators and count non-empty items
    final ingredientsList = ingredients
        .split(RegExp(r'[,;\n]'))
        .where((ingredient) => ingredient.trim().isNotEmpty)
        .toList();
    
    return ingredientsList.length;
  }

  /// Get formatted ingredients list
  List<String> get ingredientsList {
    if (ingredients.isEmpty) return [];
    
    // Split by common separators and clean up
    return ingredients
        .split(RegExp(r'[,;\n]'))
        .map((ingredient) => ingredient.trim())
        .where((ingredient) => ingredient.isNotEmpty)
        .toList();
  }

  /// Get formatted ingredients as string with bullet points
  String get formattedIngredientsString {
    if (ingredientsList.isEmpty) return 'Tidak ada bahan';
    
    return ingredientsList
        .map((ingredient) => '• $ingredient')
        .join('\n');
  }
}

class NutritionInfo {
  final int calories;
  final double protein;
  final double carbs;
  final double fat;

  NutritionInfo({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  factory NutritionInfo.fromJson(Map<String, dynamic> json) {
    return NutritionInfo(
      calories: _parseInt(json['calories']),
      protein: _parseDouble(json['protein']),
      carbs: _parseDouble(json['carbs']),
      fat: _parseDouble(json['fat']),
    );
  }

  /// Helper method to safely parse integer values
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  /// Helper method to safely parse double values
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
    };
  }
}
