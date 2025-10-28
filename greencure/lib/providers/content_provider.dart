import 'package:flutter/foundation.dart';
import '../models/tutorial_model.dart';
import '../models/recipe_model.dart';
import '../models/gallery_model.dart';
import '../services/api_service.dart';

/// Content provider for managing tutorials, recipes, and galleries
/// 
/// This provider handles all content-related operations including fetching,
/// caching, and managing state for tutorials, recipes, and gallery items.
class ContentProvider with ChangeNotifier {
  // ==================== TUTORIALS ====================
  List<TutorialModel> _tutorials = [];
  bool _tutorialsLoading = false;
  String? _tutorialsError;
  int _tutorialsCurrentPage = 1;
  bool _tutorialsHasMore = true;

  // ==================== RECIPES ====================
  List<RecipeModel> _recipes = [];
  bool _recipesLoading = false;
  String? _recipesError;
  int _recipesCurrentPage = 1;
  bool _recipesHasMore = true;

  // ==================== GALLERIES ====================
  List<GalleryModel> _galleries = [];
  bool _galleriesLoading = false;
  String? _galleriesError;
  int _galleriesCurrentPage = 1;
  bool _galleriesHasMore = true;

  // ==================== SEARCH ====================
  Map<String, dynamic> _searchResults = {};
  bool _searchLoading = false;
  String? _searchError;

  // ==================== REFRESH ALL CONTENT ====================

  /// Refresh all content immediately (force update cache)
  Future<void> refreshAllContent() async {
    try {
      await Future.wait([
        refreshTutorials(),
        refreshRecipes(),
        refreshGalleries(),
      ]);
    } catch (e) {
      if (kDebugMode) {
        print('Error refreshing all content: $e');
      }
      rethrow;
    }
  }

  // ==================== GETTERS ====================
  
  // Tutorials
  List<TutorialModel> get tutorials => _tutorials;
  bool get tutorialsLoading => _tutorialsLoading;
  String? get tutorialsError => _tutorialsError;
  bool get tutorialsHasMore => _tutorialsHasMore;

  // Recipes
  List<RecipeModel> get recipes => _recipes;
  bool get recipesLoading => _recipesLoading;
  String? get recipesError => _recipesError;
  bool get recipesHasMore => _recipesHasMore;

  // Galleries
  List<GalleryModel> get galleries => _galleries;
  bool get galleriesLoading => _galleriesLoading;
  String? get galleriesError => _galleriesError;
  bool get galleriesHasMore => _galleriesHasMore;

  // Search
  Map<String, dynamic> get searchResults => _searchResults;
  bool get searchLoading => _searchLoading;
  String? get searchError => _searchError;

  // ==================== TUTORIAL METHODS ====================

  /// Refresh tutorials immediately (force update cache)
  Future<void> refreshTutorials({
    String? difficulty,
    String? search,
  }) async {
    await loadTutorials(
      difficulty: difficulty,
      search: search,
      refresh: true,
    );
  }

  /// Load tutorials with optional filters
  Future<void> loadTutorials({
    String? difficulty,
    String? search,
    bool refresh = false,
  }) async {
    if (refresh) {
      _tutorials = [];
      _tutorialsCurrentPage = 1;
      _tutorialsHasMore = true;
    }

    if (!_tutorialsHasMore || _tutorialsLoading) return;

    _tutorialsLoading = true;
    _tutorialsError = null;
    notifyListeners();

    try {
      final response = await ApiService.getTutorials(
        difficulty: difficulty,
        search: search,
        page: _tutorialsCurrentPage,
      );

      if (response['success'] == true) {
        final data = response['data'];
        final tutorialsData = data['data'] as List;
        
        final newTutorials = tutorialsData
            .map((json) => TutorialModel.fromJson(json))
            .toList();

        if (refresh) {
          _tutorials = newTutorials;
        } else {
          _tutorials.addAll(newTutorials);
        }

        _tutorialsCurrentPage++;
        _tutorialsHasMore = data['next_page_url'] != null;
      } else {
        _tutorialsError = response['message'] ?? 'Failed to load tutorials';
      }
    } on ApiException catch (e) {
      _tutorialsError = e.message;
    } catch (e) {
      _tutorialsError = 'Failed to load tutorials: $e';
    } finally {
      _tutorialsLoading = false;
      notifyListeners();
    }
  }

  /// Get single tutorial by ID
  Future<TutorialModel?> getTutorial(int id) async {
    try {
      final response = await ApiService.getTutorial(id.toString());
      
      if (response['success'] == true) {
        return TutorialModel.fromJson(response['data']);
      }
    } on ApiException catch (e) {
      print('Error loading tutorial: ${e.message}');
    } catch (e) {
      print('Error loading tutorial: $e');
    }
    return null;
  }

  // ==================== RECIPE METHODS ====================

  /// Refresh recipes immediately (force update cache)
  Future<void> refreshRecipes({
    String? difficulty,
    int? maxTime,
    String? search,
  }) async {
    await loadRecipes(
      difficulty: difficulty,
      maxTime: maxTime,
      search: search,
      refresh: true,
    );
  }

  /// Load recipes with optional filters
  Future<void> loadRecipes({
    String? difficulty,
    int? maxTime,
    String? search,
    bool refresh = false,
  }) async {
    if (refresh) {
      _recipes = [];
      _recipesCurrentPage = 1;
      _recipesHasMore = true;
    }

    if (!_recipesHasMore || _recipesLoading) return;

    _recipesLoading = true;
    _recipesError = null;
    notifyListeners();

    try {
      final response = await ApiService.getRecipes(
        difficulty: difficulty,
        maxTime: maxTime,
        search: search,
        page: _recipesCurrentPage,
      );

      if (response['success'] == true) {
        final data = response['data'];
        final recipesData = data['data'] as List;
        
        print('📋 Loading ${recipesData.length} recipes...');
        
        final newRecipes = <RecipeModel>[];
        for (int i = 0; i < recipesData.length; i++) {
          try {
            final recipe = RecipeModel.fromJson(recipesData[i]);
            newRecipes.add(recipe);
            print('✅ Recipe ${i + 1}: ${recipe.title}');
          } catch (e) {
            print('❌ Error parsing recipe ${i + 1}: $e');
            print('📄 Recipe data: ${recipesData[i]}');
            // Continue with other recipes instead of failing completely
          }
        }

        if (refresh) {
          _recipes = newRecipes;
        } else {
          _recipes.addAll(newRecipes);
        }

        _recipesCurrentPage++;
        _recipesHasMore = data['next_page_url'] != null;
      } else {
        _recipesError = response['message'] ?? 'Failed to load recipes';
      }
    } on ApiException catch (e) {
      _recipesError = e.message;
    } catch (e) {
      _recipesError = 'Failed to load recipes: $e';
    } finally {
      _recipesLoading = false;
      notifyListeners();
    }
  }

  /// Get single recipe by ID
  Future<RecipeModel?> getRecipe(int id) async {
    try {
      final response = await ApiService.getRecipe(id.toString());
      
      if (response['success'] == true) {
        return RecipeModel.fromJson(response['data']);
      }
    } on ApiException catch (e) {
      print('Error loading recipe: ${e.message}');
    } catch (e) {
      print('Error loading recipe: $e');
    }
    return null;
  }

  // ==================== GALLERY METHODS ====================

  /// Refresh galleries immediately (force update cache)
  Future<void> refreshGalleries({
    String? category,
    String? search,
  }) async {
    await loadGalleries(
      category: category,
      search: search,
      refresh: true,
    );
  }

  /// Load galleries with optional filters
  Future<void> loadGalleries({
    String? category,
    String? search,
    bool refresh = false,
  }) async {
    if (refresh) {
      _galleries = [];
      _galleriesCurrentPage = 1;
      _galleriesHasMore = true;
    }

    if (!_galleriesHasMore || _galleriesLoading) return;

    _galleriesLoading = true;
    _galleriesError = null;
    notifyListeners();

    try {
      final response = await ApiService.getGalleries(
        category: category,
        search: search,
        page: _galleriesCurrentPage,
      );

      if (response['success'] == true) {
        final data = response['data'];
        final galleriesData = data['data'] as List;
        
        final newGalleries = galleriesData
            .map((json) => GalleryModel.fromJson(json))
            .toList();

        if (refresh) {
          _galleries = newGalleries;
        } else {
          _galleries.addAll(newGalleries);
        }

        _galleriesCurrentPage++;
        _galleriesHasMore = data['next_page_url'] != null;
      } else {
        _galleriesError = response['message'] ?? 'Failed to load galleries';
      }
    } on ApiException catch (e) {
      _galleriesError = e.message;
    } catch (e) {
      _galleriesError = 'Failed to load galleries: $e';
    } finally {
      _galleriesLoading = false;
      notifyListeners();
    }
  }

  /// Get single gallery item by ID
  Future<GalleryModel?> getGallery(int id) async {
    try {
      final response = await ApiService.getGallery(id.toString());
      
      if (response['success'] == true) {
        return GalleryModel.fromJson(response['data']);
      }
    } on ApiException catch (e) {
      print('Error loading gallery: ${e.message}');
    } catch (e) {
      print('Error loading gallery: $e');
    }
    return null;
  }

  // ==================== SEARCH METHODS ====================

  /// Perform global search across all content types
  Future<void> globalSearch(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = {};
      return;
    }

    _searchLoading = true;
    _searchError = null;
    notifyListeners();

    try {
      final response = await ApiService.globalSearch(query);

      if (response['success'] == true) {
        _searchResults = response['data'];
      } else {
        _searchError = response['message'] ?? 'Search failed';
      }
    } on ApiException catch (e) {
      _searchError = e.message;
    } catch (e) {
      _searchError = 'Search failed: $e';
    } finally {
      _searchLoading = false;
      notifyListeners();
    }
  }

  // ==================== UTILITY METHODS ====================

  /// Clear all content and reset state
  void clearAll() {
    _tutorials = [];
    _tutorialsLoading = false;
    _tutorialsError = null;
    _tutorialsCurrentPage = 1;
    _tutorialsHasMore = true;

    _recipes = [];
    _recipesLoading = false;
    _recipesError = null;
    _recipesCurrentPage = 1;
    _recipesHasMore = true;

    _galleries = [];
    _galleriesLoading = false;
    _galleriesError = null;
    _galleriesCurrentPage = 1;
    _galleriesHasMore = true;

    _searchResults = {};
    _searchLoading = false;
    _searchError = null;

    notifyListeners();
  }

  /// Clear error messages
  void clearErrors() {
    _tutorialsError = null;
    _recipesError = null;
    _galleriesError = null;
    _searchError = null;
    notifyListeners();
  }
}
