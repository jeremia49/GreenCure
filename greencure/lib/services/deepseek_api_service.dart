import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/chat_message_model.dart';

/// DeepSeek API Service using GreenCure server proxy
/// 
/// This service provides async proxied access to DeepSeek AI through the GreenCure server.
/// It supports both regular chat and streaming responses for real-time chat experience.
class DeepSeekApiService {
  /// Send a message to DeepSeek AI via GreenCure server proxy with streaming
  static Stream<String> sendMessageStream(String userMessage, {List<ChatMessage>? chatHistory}) async* {
    try {
      print('🔍 DeepSeek API: Attempting to connect to ${ApiConfig.deepSeekStreamEndpoint}');
      
      final request = http.Request('POST', Uri.parse(ApiConfig.deepSeekStreamEndpoint));
      request.headers.addAll({
        'Content-Type': 'application/json',
        'Accept': 'text/event-stream',
      });
      
      request.body = jsonEncode({
        'messages': _buildMessagesArray(userMessage, chatHistory),
        'model': 'deepseek-chat',
        'temperature': 0.7,
        'max_tokens': 1000,
      });

      print('📤 DeepSeek API: Sending request...');
      final streamedResponse = await request.send();
      print('📥 DeepSeek API: Response status: ${streamedResponse.statusCode}');
      
      if (streamedResponse.statusCode == 200) {
        String buffer = '';
        await for (final chunk in streamedResponse.stream.transform(utf8.decoder)) {
          buffer += chunk;
          
          // Split by newlines to handle multiple JSON objects
          final lines = buffer.split('\n');
          
          // Keep the last incomplete line in buffer
          buffer = lines.isNotEmpty && !chunk.endsWith('\n') ? lines.removeLast() : '';
          
          for (final line in lines) {
            if (line.trim().isEmpty) continue;
            if (line.startsWith('data: ')) {
              final data = line.substring(6); // Remove 'data: ' prefix
              
              if (data.trim() == '[DONE]') {
                return; // End of stream
              }
              
              try {
                final jsonData = jsonDecode(data);
                final choices = jsonData['choices'] as List?;
                
                if (choices != null && choices.isNotEmpty) {
                  final delta = choices[0]['delta'];
                  if (delta != null && delta['content'] != null) {
                    final content = delta['content'] as String;
                    if (content.isNotEmpty) {
                      yield content;
                    }
                  }
                }
              } catch (e) {
                // Skip invalid JSON chunks
                continue;
              }
            }
          }
        }
      } else {
        print('❌ DeepSeek API: Request failed with status ${streamedResponse.statusCode}');
        // Try to read error response
        try {
          final errorBody = await streamedResponse.stream.transform(utf8.decoder).join();
          print('❌ DeepSeek API: Error response: $errorBody');
        } catch (e) {
          print('❌ DeepSeek API: Could not read error response: $e');
        }
        throw HttpException('API request failed with status: ${streamedResponse.statusCode}');
      }
    } on SocketException catch (e) {
      print('❌ DeepSeek API: Socket exception: $e');
      throw Exception('Tidak ada koneksi internet. Silakan periksa koneksi Anda.');
    } on HttpException catch (e) {
      print('❌ DeepSeek API: HTTP exception: ${e.message}');
      throw Exception('Terjadi kesalahan saat menghubungi server: ${e.message}');
    } catch (e) {
      print('❌ DeepSeek API: Unexpected error: $e');
      throw Exception('Terjadi kesalahan yang tidak terduga: $e');
    }
  }

  /// Send a message to DeepSeek AI via GreenCure server proxy (non-streaming)
  static Future<String> sendMessage(String userMessage, {List<ChatMessage>? chatHistory}) async {
    try {
      print('🔍 DeepSeek API: Attempting to connect to ${ApiConfig.deepSeekChatEndpoint}');
      
      final response = await http.post(
        Uri.parse(ApiConfig.deepSeekChatEndpoint),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'messages': _buildMessagesArray(userMessage, chatHistory),
          'model': 'deepseek-chat',
          'temperature': 0.7,
          'max_tokens': 1000,
        }),
      );

      print('📥 DeepSeek API: Response status: ${response.statusCode}');
      print('📥 DeepSeek API: Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['success'] == true && data['data'] != null) {
          final choices = data['data']['choices'] as List?;
          if (choices != null && choices.isNotEmpty) {
            final message = choices[0]['message'];
            if (message != null && message['content'] != null) {
              return message['content'] as String;
            }
          }
        }
        
        // Fallback to error message from API
        return data['message'] ?? 'Maaf, tidak dapat memproses permintaan Anda.';
      } else {
        print('❌ DeepSeek API: Request failed with status ${response.statusCode}');
        print('❌ DeepSeek API: Error response: ${response.body}');
        
        try {
          final errorData = jsonDecode(response.body);
          final message = errorData['message'] ?? 'API request failed';
          
          // Handle specific error cases
          if (response.statusCode == 429) {
            throw Exception('Server sedang sibuk. Silakan coba lagi dalam beberapa menit.');
          } else if (response.statusCode == 500) {
            throw Exception('Server mengalami masalah. Silakan coba lagi nanti.');
          } else if (response.statusCode == 404) {
            throw Exception('Layanan tidak tersedia. Silakan coba lagi nanti.');
          } else {
            throw Exception(message);
          }
        } catch (e) {
          if (e is Exception) {
            rethrow;
          }
          throw HttpException('API request failed with status: ${response.statusCode}');
        }
      }
    } on SocketException catch (e) {
      print('❌ DeepSeek API: Socket exception: $e');
      throw Exception('Tidak ada koneksi internet. Silakan periksa koneksi Anda.');
    } on HttpException catch (e) {
      print('❌ DeepSeek API: HTTP exception: ${e.message}');
      throw Exception('Terjadi kesalahan saat menghubungi server: ${e.message}');
    } catch (e) {
      print('❌ DeepSeek API: Unexpected error: $e');
      throw Exception('Terjadi kesalahan yang tidak terduga: $e');
    }
  }

  /// Check if DeepSeek API is healthy and accessible
  static Future<bool> checkHealth() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.deepSeekHealthEndpoint),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Get available DeepSeek models
  static Future<List<Map<String, String>>> getAvailableModels() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.greencureBaseUrl}/deepseek/models'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final models = data['data']['models'] as List?;
          if (models != null) {
            return models.cast<Map<String, String>>();
          }
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Build messages array with chat history for API requests
  static List<Map<String, String>> _buildMessagesArray(String userMessage, List<ChatMessage>? chatHistory) {
    final messages = <Map<String, String>>[
      {
        'role': 'system',
        'content': _getSystemPrompt(),
      },
    ];
    
    // Add chat history if provided (limit to last 20 messages to prevent API limits)
    if (chatHistory != null && chatHistory.isNotEmpty) {
      final limitedHistory = chatHistory.length > 20 
          ? chatHistory.sublist(chatHistory.length - 20) 
          : chatHistory;
      
      for (final message in limitedHistory) {
        // Skip empty or loading messages
        if (message.content.trim().isNotEmpty && !message.isLoading) {
          messages.add({
            'role': message.isUser ? 'user' : 'assistant',
            'content': message.content,
          });
        }
      }
    }
    
    // Add current user message
    messages.add({
      'role': 'user',
      'content': userMessage,
    });
    
    return messages;
  }

  /// Get system prompt for herbal health consultation
  static String _getSystemPrompt() {
    return '''Anda adalah seorang ahli herbal dan konsultan kesehatan yang berpengalaman. 
Nama kamu adalah dr. GreenCure. Tugas Anda adalah memberikan saran dan informasi tentang kesehatan herbal dengan cara yang:
1. Informatif dan berdasarkan pengetahuan herbal tradisional
2. Selalu mengingatkan bahwa konsultasi ini tidak menggantikan saran medis profesional
3. Fokus pada tanaman herbal Indonesia dan penggunaannya
4. Memberikan informasi yang aman dan bertanggung jawab
5. Menyarankan untuk berkonsultasi dengan dokter jika gejala serius

Jawab dalam bahasa Indonesia yang mudah dipahami dan ramah. Jawab dalam bentuk markdown.''';
  }

  /// Check if the service is available (GreenCure server is accessible)
  static bool get isServiceAvailable => ApiConfig.isGreencureConfigured;

  /// Get a sample response for testing when service is not available
  static String getSampleResponse(String userMessage) {
    final message = userMessage.toLowerCase();
    
    if (message.contains('jahe') || message.contains('ginger')) {
      return '''# Jahe - Tanaman Herbal Berkhasiat

Jahe adalah tanaman herbal yang sangat **bermanfaat** untuk kesehatan. 
Jahe dapat membantu meredakan mual, meningkatkan sistem kekebalan tubuh, dan mengurangi peradangan.

## Cara Penggunaan:
- Minum air jahe hangat di pagi hari
- Tambahkan jahe segar ke dalam masakan  
- Buat teh jahe dengan merebus jahe segar

> ⚠️ **Peringatan**: Konsultasikan dengan dokter jika Anda memiliki kondisi medis tertentu atau sedang mengonsumsi obat-obatan.''';
    } else if (message.contains('kunyit') || message.contains('turmeric')) {
      return '''# Kunyit - Rempah Emas untuk Kesehatan

Kunyit adalah rempah-rempah yang memiliki banyak **manfaat kesehatan**. 
Kunyit mengandung kurkumin yang memiliki sifat anti-inflamasi dan antioksidan.

## Manfaat Kunyit:
- Meredakan peradangan
- Meningkatkan fungsi otak
- Membantu pencernaan
- Meningkatkan sistem kekebalan tubuh

## Cara Penggunaan:
- Tambahkan kunyit ke dalam masakan
- Minum susu kunyit (golden milk)
- Konsumsi suplemen kunyit (dengan konsultasi dokter)

> ⚠️ **Peringatan**: Kunyit dapat berinteraksi dengan obat pengencer darah. Konsultasikan dengan dokter sebelum mengonsumsinya.''';
    } else if (message.contains('sakit') || message.contains('gejala')) {
      return '''# Konsultasi Gejala Kesehatan

Saya memahami kekhawatiran Anda tentang gejala yang dialami. 
Untuk gejala kesehatan, sangat penting untuk:

## Langkah Penting:
1. **Berkonsultasi** dengan dokter atau tenaga medis profesional
2. **Tidak mengandalkan** saran herbal saja untuk kondisi serius
3. **Mencatat** gejala yang dialami dan durasinya

## Tanaman Herbal Pendukung:
- **Jahe** untuk mual dan pencernaan
- **Kunyit** untuk anti-inflamasi
- **Temulawak** untuk kesehatan hati
- **Kencur** untuk batuk dan flu

> ⚠️ **Penting**: Jika gejala serius atau berkelanjutan, segera hubungi dokter atau layanan kesehatan terdekat.''';
    } else {
      return '''# Selamat Datang di Konsultasi Herbal

Terima kasih atas pertanyaan Anda tentang **kesehatan herbal**. 
Saya siap membantu memberikan informasi tentang tanaman herbal dan penggunaannya untuk kesehatan.

## Topik yang Bisa Kita Diskusikan:
- **Manfaat** berbagai tanaman herbal Indonesia
- **Cara pengolahan** dan konsumsi herbal yang aman
- **Kombinasi herbal** untuk kondisi kesehatan tertentu
- **Tips hidup sehat** dengan herbal

> Silakan tanyakan hal spesifik yang ingin Anda ketahui tentang kesehatan herbal!''';
    }
  }
}
