# GreenCure API Integration

This document explains how the GreenCure Flutter app integrates with the GreenCure server API.

## Overview

The app now uses real API endpoints instead of mock data. All content (tutorials, recipes, galleries) is fetched from the GreenCure server at ``.

## Architecture

### API Service (`lib/services/api_service.dart`)
- Centralized API communication
- Handles authentication tokens
- Provides methods for all endpoints
- Includes proper error handling

### Models (`lib/models/`)
- Updated to match API response structure
- Include helper methods for display formatting
- Support for all API fields

### Providers (`lib/providers/`)
- `AuthProvider`: Handles user authentication
- `ContentProvider`: Manages content (tutorials, recipes, galleries)
- `AppProvider`: Coordinates between providers

## Key Features

### Authentication
- User registration and login
- Token-based authentication
- Password reset functionality
- Automatic token management

### Content Management
- Paginated content loading
- Search and filtering
- Error handling and retry mechanisms
- Loading states

### Search
- Global search across all content types
- Filtered search within content categories
- Real-time search results

## Usage Examples

### 1. Authentication

```dart
// Register new user
final response = await ApiService.register(
  name: 'John Doe',
  email: 'john@example.com',
  password: 'password123',
  passwordConfirmation: 'password123',
);

// Login
final loginResponse = await ApiService.login(
  email: 'john@example.com',
  password: 'password123',
);

// Set auth token
if (loginResponse['success'] == true) {
  final token = loginResponse['data']['token'];
  ApiService.setAuthToken(token);
}
```

### 2. Fetching Content

```dart
// Get tutorials with filters
final tutorials = await ApiService.getTutorials(
  difficulty: 'beginner',
  search: 'gardening',
  page: 1,
);

// Get recipes with time filter
final recipes = await ApiService.getRecipes(
  difficulty: 'beginner',
  maxTime: 30,
  search: 'herbal',
  page: 1,
);

// Get gallery items by category
final galleries = await ApiService.getGalleries(
  category: 'plants',
  search: 'herbs',
  page: 1,
);
```

### 3. Using Providers

```dart
// In your widget
Consumer<AppProvider>(
  builder: (context, appProvider, child) {
    final contentProvider = appProvider.contentProvider;
    
    // Check loading state
    if (contentProvider.tutorialsLoading) {
      return CircularProgressIndicator();
    }
    
    // Check for errors
    if (contentProvider.tutorialsError != null) {
      return ErrorWidget(contentProvider.tutorialsError!);
    }
    
    // Display content
    final tutorials = appProvider.getFilteredTutorials();
    return ListView.builder(
      itemCount: tutorials.length,
      itemBuilder: (context, index) {
        return TutorialCard(tutorial: tutorials[index]);
      },
    );
  },
)
```

### 4. Global Search

```dart
// Perform global search
final searchResults = await ApiService.globalSearch('herbal tea');

if (searchResults['success'] == true) {
  final results = searchResults['data'];
  final tutorials = results['tutorials'] ?? [];
  final recipes = results['recipes'] ?? [];
  final galleries = results['galleries'] ?? [];
}
```

## Error Handling

The API service includes comprehensive error handling:

```dart
try {
  final response = await ApiService.getTutorials();
  // Handle success
} on ApiException catch (e) {
  // Handle API errors
  print('API Error: ${e.message}');
  print('Status Code: ${e.statusCode}');
  if (e.errors != null) {
    print('Validation Errors: ${e.errors}');
  }
} catch (e) {
  // Handle unexpected errors
  print('Unexpected error: $e');
}
```

## Configuration

### API Base URL
The API base URL is configured in `lib/config/api_config.dart`:



### Authentication
Authentication tokens are automatically managed by the `AuthProvider` and stored in SharedPreferences.

## Model Updates

### UserModel
- Now includes all API fields (id, isAdmin, emailVerifiedAt, etc.)
- Proper type handling for dates and booleans

### RecipeModel
- Updated to match API structure
- Includes nutrition information
- Helper methods for display formatting

### TutorialModel
- Added video support
- Duration and difficulty handling
- Formatted duration display

### GalleryModel
- Category-based organization
- Tag support
- Image alt text support

## Provider Integration

### AuthProvider
- Real API authentication
- Token management
- User session handling

### ContentProvider
- Paginated content loading
- Search and filtering
- Error state management
- Loading state management

### AppProvider
- Coordinates content providers
- Global search functionality
- Content filtering

## Best Practices

1. **Always check loading states** before displaying content
2. **Handle errors gracefully** with retry mechanisms
3. **Use pagination** for large content lists
4. **Implement search debouncing** for better performance
5. **Cache content** when appropriate
6. **Handle network connectivity** issues

## Testing

The API integration includes comprehensive error handling and can be tested with:

1. **Valid credentials** for successful operations
2. **Invalid credentials** for error handling
3. **Network issues** for offline scenarios
4. **Empty responses** for edge cases

## Migration from Mock Data

The app has been updated to use real API data instead of mock data:

1. **Models updated** to match API structure
2. **Providers refactored** to use API service
3. **Screens updated** to handle loading/error states
4. **Authentication integrated** with real endpoints

## Future Enhancements

1. **Offline support** with local caching
2. **Image optimization** for better performance
3. **Push notifications** for new content
4. **User preferences** and personalization
5. **Content bookmarking** and favorites

## Troubleshooting

### Common Issues

1. **Authentication errors**: Check if token is set correctly
2. **Network errors**: Verify internet connectivity
3. **API errors**: Check server status and endpoint availability
4. **Parsing errors**: Verify model structure matches API response

### Debug Tips

1. Enable debug logging in API service
2. Check network requests in browser dev tools
3. Verify API responses match expected format
4. Test with different network conditions

This integration provides a robust foundation for the GreenCure app to work with real server data while maintaining good user experience and error handling.
