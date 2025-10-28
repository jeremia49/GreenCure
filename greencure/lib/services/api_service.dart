import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/user_model.dart';
import '../models/recipe_model.dart';
import '../models/tutorial_model.dart';
import '../models/gallery_model.dart';

/// Comprehensive API service for GreenCure server integration
/// 
/// This service handles all API communication with the GreenCure backend server.
/// It includes authentication, CRUD operations for all content types, and proper error handling.
class ApiService {
  static const String _baseUrl = 'https://greencure.my.id/api/v1';
  static String? _authToken;

  /// Set authentication token for API requests
  static void setAuthToken(String? token) {
    _authToken = token;
  }

  /// Get current authentication token
  static String? get authToken => _authToken;

  /// Get headers for API requests
  static Map<String, String> _getHeaders({bool includeAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth && _authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }

    return headers;
  }

  /// Handle API response and extract data
  static Map<String, dynamic> _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    final body = json.decode(response.body);

    if (statusCode >= 200 && statusCode < 300) {
      return body;
    } else {
      throw ApiException(
        message: body['message'] ?? 'API request failed',
        statusCode: statusCode,
        errors: body['errors'],
      );
    }
  }

  /// Handle network and parsing errors
  static Future<T> _handleRequest<T>(Future<http.Response> Function() request) async {
    try {
      final response = await request();
      final data = _handleResponse(response);
      return data as T;
    } on SocketException {
      throw ApiException(message: 'Tidak ada koneksi internet. Silakan periksa koneksi Anda.');
    } on HttpException catch (e) {
      throw ApiException(message: 'Terjadi kesalahan saat menghubungi server: ${e.message}');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Terjadi kesalahan yang tidak terduga: $e');
    }
  }

  // ==================== AUTHENTICATION ENDPOINTS ====================

  /// Register a new user
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    return await _handleRequest<Map<String, dynamic>>(() async {
      return await http.post(
        Uri.parse('$_baseUrl/register'),
        headers: _getHeaders(includeAuth: false),
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );
    });
  }

  /// Login user and get access token
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    return await _handleRequest<Map<String, dynamic>>(() async {
      return await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: _getHeaders(includeAuth: false),
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );
    });
  }

  /// Get current authenticated user information
  static Future<Map<String, dynamic>> getCurrentUser() async {
    return await _handleRequest<Map<String, dynamic>>(() async {
      return await http.get(
        Uri.parse('$_baseUrl/me'),
        headers: _getHeaders(),
      );
    });
  }

  /// Logout user and revoke token
  static Future<Map<String, dynamic>> logout() async {
    return await _handleRequest<Map<String, dynamic>>(() async {
      return await http.post(
        Uri.parse('$_baseUrl/logout'),
        headers: _getHeaders(),
      );
    });
  }

  /// Send password reset link to user's email
  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    return await _handleRequest<Map<String, dynamic>>(() async {
      return await http.post(
        Uri.parse('$_baseUrl/forgot-password'),
        headers: _getHeaders(includeAuth: false),
        body: json.encode({'email': email}),
      );
    });
  }

  /// Reset user password using token from email
  static Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    return await _handleRequest<Map<String, dynamic>>(() async {
      return await http.post(
        Uri.parse('$_baseUrl/reset-password'),
        headers: _getHeaders(includeAuth: false),
        body: json.encode({
          'token': token,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );
    });
  }

  // ==================== TUTORIAL ENDPOINTS ====================

  /// Get paginated list of tutorials with optional filters
  static Future<Map<String, dynamic>> getTutorials({
    String? difficulty,
    String? search,
    int page = 1,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
    };

    if (difficulty != null) queryParams['difficulty'] = difficulty;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    final uri = Uri.parse('$_baseUrl/tutorials').replace(
      queryParameters: queryParams,
    );

    return await _handleRequest<Map<String, dynamic>>(() async {
      return await http.get(uri, headers: _getHeaders());
    });
  }

  /// Get single tutorial by ID
  static Future<Map<String, dynamic>> getTutorial(String id) async {
    return await _handleRequest<Map<String, dynamic>>(() async {
      return await http.get(
        Uri.parse('$_baseUrl/tutorials/$id'),
        headers: _getHeaders(),
      );
    });
  }

  // ==================== RECIPE ENDPOINTS ====================

  /// Get paginated list of recipes with optional filters
  static Future<Map<String, dynamic>> getRecipes({
    String? difficulty,
    int? maxTime,
    String? search,
    int page = 1,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
    };

    if (difficulty != null) queryParams['difficulty'] = difficulty;
    if (maxTime != null) queryParams['max_time'] = maxTime.toString();
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    final uri = Uri.parse('$_baseUrl/recipes').replace(
      queryParameters: queryParams,
    );

    return await _handleRequest<Map<String, dynamic>>(() async {
      return await http.get(uri, headers: _getHeaders());
    });
  }

  /// Get single recipe by ID
  static Future<Map<String, dynamic>> getRecipe(String id) async {
    return await _handleRequest<Map<String, dynamic>>(() async {
      return await http.get(
        Uri.parse('$_baseUrl/recipes/$id'),
        headers: _getHeaders(),
      );
    });
  }

  // ==================== GALLERY ENDPOINTS ====================

  /// Get paginated list of gallery items with optional filters
  static Future<Map<String, dynamic>> getGalleries({
    String? category,
    String? search,
    int page = 1,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
    };

    if (category != null) queryParams['category'] = category;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    final uri = Uri.parse('$_baseUrl/galleries').replace(
      queryParameters: queryParams,
    );

    return await _handleRequest<Map<String, dynamic>>(() async {
      return await http.get(uri, headers: _getHeaders());
    });
  }

  /// Get single gallery item by ID
  static Future<Map<String, dynamic>> getGallery(String id) async {
    return await _handleRequest<Map<String, dynamic>>(() async {
      return await http.get(
        Uri.parse('$_baseUrl/galleries/$id'),
        headers: _getHeaders(),
      );
    });
  }

  // ==================== SEARCH ENDPOINT ====================

  /// Global search across all content types
  static Future<Map<String, dynamic>> globalSearch(String query) async {
    return await _handleRequest<Map<String, dynamic>>(() async {
      return await http.get(
        Uri.parse('$_baseUrl/search').replace(
          queryParameters: {'q': query},
        ),
        headers: _getHeaders(),
      );
    });
  }
}

/// Custom exception class for API errors
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  ApiException({
    required this.message,
    this.statusCode,
    this.errors,
  });

  @override
  String toString() => 'ApiException: $message';
}
