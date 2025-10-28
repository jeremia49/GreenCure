/// API Configuration for the app
/// 
/// This file contains configuration for external APIs used in the application.
/// For production, these should be stored securely using environment variables
/// or a secure configuration service.

class ApiConfig {
  // ==================== GREENCURE SERVER CONFIGURATION ====================
  
  /// GreenCure Server Base URL
  static const String greencureBaseUrl = 'https://greencure.my.id/api/v1';
  
  /// Check if GreenCure server is available
  static bool get isGreencureConfigured => greencureBaseUrl.isNotEmpty;
  
  /// DeepSeek Chat Endpoint (Proxied through GreenCure server)
  static String get deepSeekChatEndpoint => '$greencureBaseUrl/deepseek/chat';
  
  /// DeepSeek Streaming Endpoint (Proxied through GreenCure server)
  static String get deepSeekStreamEndpoint => '$greencureBaseUrl/deepseek/stream';
  
  /// DeepSeek Health Check Endpoint
  static String get deepSeekHealthEndpoint => '$greencureBaseUrl/deepseek/health';
  
  // ==================== DEEPSEEK API CONFIGURATION ====================
  
  /// DeepSeek API Configuration
  /// 
  /// To get your API key:
  /// 1. Visit https://platform.deepseek.com/
  /// 2. Sign up for an account
  /// 3. Generate an API key from your dashboard
  /// 4. Replace the placeholder below with your actual API key
  static const String deepSeekApiKey = 'YOUR_DEEPSEEK_API_KEY_HERE';
  
  /// DeepSeek API Base URL
  static const String deepSeekBaseUrl = 'https://api.deepseek.com/v1';
  
  /// DeepSeek Model to use for chat completions
  static const String deepSeekModel = 'deepseek-chat';
  
  /// Maximum tokens for API responses
  static const int maxTokens = 1000;
  
  /// Temperature for response generation (0.0 to 1.0)
  static const double temperature = 0.7;
  
  /// Check if DeepSeek API key is configured
  static bool get isDeepSeekConfigured => 
      deepSeekApiKey != 'YOUR_DEEPSEEK_API_KEY_HERE' && 
      deepSeekApiKey.isNotEmpty;
  
  /// Get API key with validation
  static String getDeepSeekApiKey() {
    if (!isDeepSeekConfigured) {
      throw Exception('DeepSeek API key is not configured. Please set your API key in lib/config/api_config.dart');
    }
    return deepSeekApiKey;
  }
}
