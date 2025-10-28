import 'package:flutter/foundation.dart';
import '../models/tutorial_model.dart';
import '../models/recipe_model.dart';
import '../models/gallery_model.dart';
import 'content_provider.dart';

class AppProvider with ChangeNotifier {
  final ContentProvider _contentProvider = ContentProvider();
  bool _isInitialized = false;
  bool _isLoading = false;
  String _searchQuery = '';

  // Getters
  ContentProvider get contentProvider => _contentProvider;
  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  // Initialize app data
  Future<void> initializeData() async {
    if (_isInitialized) return;

    _isLoading = true;
    notifyListeners();

    try {
      // Load initial content
      await Future.wait([
        _contentProvider.loadTutorials(refresh: true),
        _contentProvider.loadRecipes(refresh: true),
        _contentProvider.loadGalleries(refresh: true),
      ]);
      
      _isInitialized = true;
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing data: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Set search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Clear search query
  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  // Clear search and refresh content for individual screens
  Future<void> clearSearchAndRefreshContent() async {
    _searchQuery = '';
    await refreshAllContent();
  }

  // Perform global search
  Future<void> performGlobalSearch(String query) async {
    if (query.trim().isEmpty) {
      _searchQuery = '';
      notifyListeners();
      return;
    }

    _searchQuery = query;
    await _contentProvider.globalSearch(query);
    notifyListeners();
  }

  // ==================== REFRESH METHODS ====================

  /// Refresh all content immediately
  Future<void> refreshAllContent() async {
    await _contentProvider.refreshAllContent();
    notifyListeners();
  }

  /// Refresh tutorials immediately
  Future<void> refreshTutorials() async {
    try {
      await _contentProvider.refreshTutorials();
    } catch (e) {
      if (kDebugMode) {
        print('Error refreshing tutorials: $e');
      }
    } finally {
      notifyListeners();
    }
  }

  /// Refresh recipes immediately
  Future<void> refreshRecipes() async {
    try {
      await _contentProvider.refreshRecipes();
    } catch (e) {
      if (kDebugMode) {
        print('Error refreshing recipes: $e');
      }
    } finally {
      notifyListeners();
    }
  }

  /// Refresh galleries immediately
  Future<void> refreshGalleries() async {
    try {
      await _contentProvider.refreshGalleries();
    } catch (e) {
      if (kDebugMode) {
        print('Error refreshing galleries: $e');
      }
    } finally {
      notifyListeners();
    }
  }

  // Get filtered tutorials based on search
  List<TutorialModel> getFilteredTutorials() {
    if (_searchQuery.trim().isEmpty) return _contentProvider.tutorials;
    
    final query = _searchQuery.trim().toLowerCase();
    return _contentProvider.tutorials.where((tutorial) =>
      tutorial.title.toLowerCase().contains(query) ||
      tutorial.description.toLowerCase().contains(query)
    ).toList();
  }

  // Get filtered recipes based on search
  List<RecipeModel> getFilteredRecipes() {
    if (_searchQuery.trim().isEmpty) return _contentProvider.recipes;
    
    final query = _searchQuery.trim().toLowerCase();
    return _contentProvider.recipes.where((recipe) =>
      recipe.title.toLowerCase().contains(query) ||
      recipe.description.toLowerCase().contains(query) ||
      recipe.ingredients.toLowerCase().contains(query)
    ).toList();
  }

  // Get filtered gallery items based on search
  List<GalleryModel> getFilteredGalleryItems() {
    if (_searchQuery.trim().isEmpty) return _contentProvider.galleries;
    
    final query = _searchQuery.trim().toLowerCase();
    return _contentProvider.galleries.where((item) =>
      item.title.toLowerCase().contains(query) ||
      item.description.toLowerCase().contains(query) ||
      item.tags.any((tag) => 
        tag.toLowerCase().contains(query)
      )
    ).toList();
  }

}
