import '../services/api_service.dart';
import '../models/user_model.dart';
import '../models/recipe_model.dart';
import '../models/tutorial_model.dart';
import '../models/gallery_model.dart';

/// Example usage of the API service
/// 
/// This file demonstrates how to use the API service for various operations
/// including authentication, content fetching, and search functionality.
class ApiUsageExample {
  
  /// Example: User Authentication Flow
  static Future<void> authenticationExample() async {
    try {
      // 1. Register a new user
      final registerResponse = await ApiService.register(
        name: 'John Doe',
        email: 'john@example.com',
        password: 'password123',
        passwordConfirmation: 'password123',
      );

      if (registerResponse['success'] == true) {
        final userData = registerResponse['data']['user'];
        final token = registerResponse['data']['token'];
        
        // Set the auth token for subsequent requests
        ApiService.setAuthToken(token);
        
        print('User registered successfully: ${userData['name']}');
      }

      // 2. Login with existing credentials
      final loginResponse = await ApiService.login(
        email: 'john@example.com',
        password: 'password123',
      );

      if (loginResponse['success'] == true) {
        final userData = loginResponse['data']['user'];
        final token = loginResponse['data']['token'];
        
        ApiService.setAuthToken(token);
        print('User logged in successfully: ${userData['name']}');
      }

      // 3. Get current user information
      final currentUserResponse = await ApiService.getCurrentUser();
      if (currentUserResponse['success'] == true) {
        final user = UserModel.fromJson(currentUserResponse['data']);
        print('Current user: ${user.name} (${user.email})');
      }

      // 4. Logout
      await ApiService.logout();
      ApiService.setAuthToken(null);
      print('User logged out successfully');

    } catch (e) {
      print('Authentication error: $e');
    }
  }

  /// Example: Fetching Content
  static Future<void> contentFetchingExample() async {
    try {
      // Set auth token (assuming user is logged in)
      ApiService.setAuthToken('your_auth_token_here');

      // 1. Fetch tutorials with filters
      final tutorialsResponse = await ApiService.getTutorials(
        difficulty: 'beginner',
        search: 'gardening',
        page: 1,
      );

      if (tutorialsResponse['success'] == true) {
        final tutorialsData = tutorialsResponse['data']['data'] as List;
        final tutorials = tutorialsData
            .map((json) => TutorialModel.fromJson(json))
            .toList();
        
        print('Found ${tutorials.length} tutorials');
        for (final tutorial in tutorials) {
          print('- ${tutorial.title} (${tutorial.difficultyDisplayName})');
        }
      }

      // 2. Fetch recipes with filters
      final recipesResponse = await ApiService.getRecipes(
        difficulty: 'beginner',
        maxTime: 30,
        search: 'herbal',
        page: 1,
      );

      if (recipesResponse['success'] == true) {
        final recipesData = recipesResponse['data']['data'] as List;
        final recipes = recipesData
            .map((json) => RecipeModel.fromJson(json))
            .toList();
        
        print('Found ${recipes.length} recipes');
        for (final recipe in recipes) {
          print('- ${recipe.title} (${recipe.totalTimeMinutes} min, ${recipe.servings} servings)');
        }
      }

      // 3. Fetch gallery items
      final galleriesResponse = await ApiService.getGalleries(
        category: 'plants',
        search: 'herbs',
        page: 1,
      );

      if (galleriesResponse['success'] == true) {
        final galleriesData = galleriesResponse['data']['data'] as List;
        final galleries = galleriesData
            .map((json) => GalleryModel.fromJson(json))
            .toList();
        
        print('Found ${galleries.length} gallery items');
        for (final gallery in galleries) {
          print('- ${gallery.title} (${gallery.categoryDisplayName})');
        }
      }

    } catch (e) {
      print('Content fetching error: $e');
    }
  }

  /// Example: Getting Single Items
  static Future<void> singleItemExample() async {
    try {
      ApiService.setAuthToken('your_auth_token_here');

      // Get a specific tutorial
      final tutorial = await ApiService.getTutorial('1');
      if (tutorial['success'] == true) {
        final tutorialModel = TutorialModel.fromJson(tutorial['data']);
        print('Tutorial: ${tutorialModel.title}');
        print('Duration: ${tutorialModel.formattedDuration}');
        print('Difficulty: ${tutorialModel.difficultyDisplayName}');
      }

      // Get a specific recipe
      final recipe = await ApiService.getRecipe('1');
      if (recipe['success'] == true) {
        final recipeModel = RecipeModel.fromJson(recipe['data']);
        print('Recipe: ${recipeModel.title}');
        print('Total time: ${recipeModel.totalTimeMinutes} minutes');
        print('Servings: ${recipeModel.servings}');
        if (recipeModel.nutritionInfo != null) {
          print('Calories: ${recipeModel.nutritionInfo!.calories}');
        }
      }

      // Get a specific gallery item
      final gallery = await ApiService.getGallery('1');
      if (gallery['success'] == true) {
        final galleryModel = GalleryModel.fromJson(gallery['data']);
        print('Gallery: ${galleryModel.title}');
        print('Category: ${galleryModel.categoryDisplayName}');
        print('Tags: ${galleryModel.tags.join(', ')}');
      }

    } catch (e) {
      print('Single item error: $e');
    }
  }

  /// Example: Global Search
  static Future<void> searchExample() async {
    try {
      ApiService.setAuthToken('your_auth_token_here');

      // Perform global search
      final searchResponse = await ApiService.globalSearch('herbal tea');
      
      if (searchResponse['success'] == true) {
        final results = searchResponse['data'];
        
        print('Search results for "herbal tea":');
        print('Total results: ${results['total_results']}');
        
        // Tutorials
        if (results['tutorials'] != null) {
          final tutorials = results['tutorials'] as List;
          print('Tutorials found: ${tutorials.length}');
          for (final tutorial in tutorials) {
            print('- Tutorial: ${tutorial['title']}');
          }
        }
        
        // Recipes
        if (results['recipes'] != null) {
          final recipes = results['recipes'] as List;
          print('Recipes found: ${recipes.length}');
          for (final recipe in recipes) {
            print('- Recipe: ${recipe['title']}');
          }
        }
        
        // Galleries
        if (results['galleries'] != null) {
          final galleries = results['galleries'] as List;
          print('Gallery items found: ${galleries.length}');
          for (final gallery in galleries) {
            print('- Gallery: ${gallery['title']}');
          }
        }
      }

    } catch (e) {
      print('Search error: $e');
    }
  }

  /// Example: Error Handling
  static Future<void> errorHandlingExample() async {
    try {
      // This will fail because we're not authenticated
      final response = await ApiService.getTutorials();
      print('Response: $response');
      
    } on ApiException catch (e) {
      print('API Error: ${e.message}');
      print('Status Code: ${e.statusCode}');
      if (e.errors != null) {
        print('Validation Errors: ${e.errors}');
      }
    } catch (e) {
      print('Unexpected error: $e');
    }
  }

  /// Example: Password Reset Flow
  static Future<void> passwordResetExample() async {
    try {
      // 1. Request password reset
      final forgotResponse = await ApiService.forgotPassword('user@example.com');
      if (forgotResponse['success'] == true) {
        print('Password reset email sent successfully');
      }

      // 2. Reset password with token (this would be done with the token from email)
      final resetResponse = await ApiService.resetPassword(
        token: 'reset_token_from_email',
        email: 'user@example.com',
        password: 'newpassword123',
        passwordConfirmation: 'newpassword123',
      );
      
      if (resetResponse['success'] == true) {
        print('Password reset successfully');
      }

    } catch (e) {
      print('Password reset error: $e');
    }
  }
}
