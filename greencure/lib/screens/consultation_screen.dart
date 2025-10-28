import 'package:flutter/material.dart';
import 'dart:math';
import '../constants/app_colors.dart';
import '../models/chat_message_model.dart';
import '../services/deepseek_api_service.dart';
import '../widgets/chat_message_bubble.dart';
import '../widgets/chat_input_field.dart';

class ConsultationScreen extends StatefulWidget {
  const ConsultationScreen({super.key});

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen> {
  final List<ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
    _checkServiceHealth();
  }

  Future<void> _checkServiceHealth() async {
    try {
      final isHealthy = await DeepSeekApiService.checkHealth();
      print('🏥 Service health check: ${isHealthy ? "Healthy" : "Unhealthy"}');
    } catch (e) {
      print('🏥 Service health check failed: $e');
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _addWelcomeMessage() {
    final welcomeMessage = ChatMessage(
      id: _generateId(),
      content: '''Halo! Saya adalah asisten AI untuk konsultasi kesehatan herbal. 
Saya siap membantu menjawab pertanyaan Anda tentang tanaman herbal, manfaatnya, dan cara penggunaannya yang aman.

Silakan tanyakan apa saja tentang kesehatan herbal! 🌿''',
      isUser: false,
      timestamp: DateTime.now(),
    );
    
    setState(() {
      _messages.add(welcomeMessage);
    });
  }

  void _sendMessage(String content) async {
    if (content.trim().isEmpty) return;

    // Add user message
    final userMessage = ChatMessage(
      id: _generateId(),
      content: content,
      isUser: true,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(userMessage);
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      if (DeepSeekApiService.isServiceAvailable) {
        // Use non-streaming chat completion
        await _handleChatCompletion(content);
      } else {
        // Use sample response for testing
        await _handleSampleResponse(content);
      }
    } catch (e) {
      // Add error message
      setState(() {
        _messages.add(ChatMessage(
          id: _generateId(),
          content: 'Maaf, terjadi kesalahan saat memproses permintaan Anda. Silakan coba lagi.',
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
    }

    _scrollToBottom();
  }

  Future<void> _handleChatCompletion(String content) async {
    try {
      // Add streaming message placeholder
      final streamingMessage = ChatMessage(
        id: _generateId(),
        content: '',
        isUser: false,
        timestamp: DateTime.now(),
        isStreaming: true,
      );

      setState(() {
        _messages.add(streamingMessage);
        _isLoading = false;
      });

      _scrollToBottom();

      // Get streaming response from DeepSeek API
      String fullResponse = '';
      String buffer = '';
      int updateCounter = 0;
      
      await for (final chunk in DeepSeekApiService.sendMessageStream(content, chatHistory: _messages)) {
        buffer += chunk;
        fullResponse += chunk;
        updateCounter++;
        
        // Update UI more frequently for better streaming experience
        // Update every chunk or when we have complete words/sentences
        final shouldUpdate = updateCounter % 2 == 0 || 
                           chunk.contains(' ') || 
                           chunk.contains('\n') || 
                           chunk.contains('.') || 
                           chunk.contains(',') ||
                           chunk.contains('!') ||
                           chunk.contains('?');
        
        if (shouldUpdate) {
          setState(() {
            final lastMessage = _messages.last;
            _messages[_messages.length - 1] = lastMessage.copyWith(
              content: fullResponse,
            );
          });
          
          // Auto-scroll to bottom as content grows
          _scrollToBottom();
        }
      }
      
      // Final update to ensure all content is displayed
      setState(() {
        final lastMessage = _messages.last;
        _messages[_messages.length - 1] = lastMessage.copyWith(
          content: fullResponse,
        );
      });

      // Mark streaming as complete
      setState(() {
        final lastMessage = _messages.last;
        _messages[_messages.length - 1] = lastMessage.copyWith(
          isStreaming: false,
        );
      });
    } catch (e) {
      // Handle specific error cases
      String errorMessage = 'Maaf, terjadi kesalahan saat memproses permintaan Anda. Silakan coba lagi.';
      
      if (e.toString().contains('Server sedang sibuk')) {
        errorMessage = 'Server sedang sibuk. Silakan coba lagi dalam beberapa menit.';
      } else if (e.toString().contains('Tidak ada koneksi internet')) {
        errorMessage = 'Tidak ada koneksi internet. Silakan periksa koneksi Anda.';
      }

      // Remove streaming message and add error response
      setState(() {
        _messages.removeLast(); // Remove streaming message
        _messages.add(ChatMessage(
          id: _generateId(),
          content: errorMessage,
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
    }
  }

  Future<void> _handleSampleResponse(String content) async {
    // Add streaming message placeholder
    final streamingMessage = ChatMessage(
      id: _generateId(),
      content: '',
      isUser: false,
      timestamp: DateTime.now(),
      isStreaming: true,
    );

    setState(() {
      _messages.add(streamingMessage);
    });

    _scrollToBottom();

    // Simulate streaming response with typing effect
    final response = DeepSeekApiService.getSampleResponse(content);
    String accumulatedResponse = '';
    
    // Simulate streaming by adding text in word boundaries for better readability
    final words = response.split(' ');
    for (int i = 0; i < words.length; i++) {
      await Future.delayed(const Duration(milliseconds: 80)); // Adjust speed as needed
      
      // Add word with space (except for the last word)
      accumulatedResponse += words[i];
      if (i < words.length - 1) {
        accumulatedResponse += ' ';
      }
      
      setState(() {
        final lastMessage = _messages.last;
        _messages[_messages.length - 1] = lastMessage.copyWith(
          content: accumulatedResponse,
        );
      });
      
      _scrollToBottom();
    }

    // Mark streaming as complete
    setState(() {
      final lastMessage = _messages.last;
      _messages[_messages.length - 1] = lastMessage.copyWith(
        isStreaming: false,
      );
      _isLoading = false;
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        // Use a slight delay to ensure the content is rendered before scrolling
        Future.delayed(const Duration(milliseconds: 50), () {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
            );
          }
        });
      }
    });
  }

  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() + 
           Random().nextInt(1000).toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gray50,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.darkGreen),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Konsultasi AI',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          if (!DeepSeekApiService.isServiceAvailable)
            IconButton(
              icon: const Icon(Icons.info_outline, color: AppColors.darkGreen),
              onPressed: () {
                _showServiceInfo();
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width > 600 ? 600 : double.infinity,
              ),
              child: _messages.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80), // Extra bottom padding
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        return ChatMessageBubble(
                          message: _messages[index],
                        );
                      },
                    ),
            ),
          ),
          ChatInputField(
            onSendMessage: _sendMessage,
            isLoading: _isLoading,
            hintText: 'Tanyakan tentang kesehatan herbal...',
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.psychology,
            size: 64,
            color: AppColors.primaryGreen,
          ),
          SizedBox(height: 16),
          Text(
            'AI Konsultan Herbal',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.darkGreen,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Siap membantu konsultasi kesehatan herbal',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.gray600,
            ),
          ),
        ],
      ),
    );
  }

  void _showServiceInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Informasi Layanan AI'),
        content: const Text(
          'Untuk menggunakan fitur AI lengkap, pastikan GreenCure server dapat diakses.\n\n'
          'Saat ini menggunakan mode demo dengan respons terbatas.\n\n'
          'Layanan AI menggunakan DeepSeek melalui server GreenCure untuk keamanan dan performa yang optimal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
