import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../constants/app_colors.dart';
import '../models/chat_message_model.dart';

class ChatMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool showTimestamp;

  const ChatMessageBubble({
    super.key,
    required this.message,
    this.showTimestamp = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: message.isUser 
            ? MainAxisAlignment.end 
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            _buildAvatar(),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: message.isUser 
                  ? CrossAxisAlignment.end 
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: message.isUser 
                        ? AppColors.primaryGreen 
                        : AppColors.lightGreen,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(message.isUser ? 16 : 4),
                      bottomRight: Radius.circular(message.isUser ? 4 : 16),
                    ),
                  ),
                  child: message.isLoading
                      ? _buildLoadingIndicator()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            message.isUser 
                                ? Text(
                                    message.content,
                                    style: TextStyle(
                                      color: AppColors.white,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  )
                                : MarkdownBody(
                                    data: message.content,
                                    styleSheet: MarkdownStyleSheet(
                                      p: TextStyle(
                                        color: AppColors.darkGreen,
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                      h1: TextStyle(
                                        color: AppColors.darkGreen,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        height: 1.3,
                                      ),
                                      h2: TextStyle(
                                        color: AppColors.darkGreen,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        height: 1.3,
                                      ),
                                      h3: TextStyle(
                                        color: AppColors.darkGreen,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        height: 1.3,
                                      ),
                                      strong: TextStyle(
                                        color: AppColors.darkGreen,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      em: TextStyle(
                                        color: AppColors.darkGreen,
                                        fontStyle: FontStyle.italic,
                                      ),
                                      listBullet: TextStyle(
                                        color: AppColors.darkGreen,
                                        fontSize: 14,
                                      ),
                                      code: TextStyle(
                                        color: AppColors.darkGreen,
                                        backgroundColor: AppColors.lightGreen.withOpacity(0.3),
                                        fontFamily: 'monospace',
                                      ),
                                      codeblockDecoration: BoxDecoration(
                                        color: AppColors.lightGreen.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                            if (message.isStreaming) ...[
                              const SizedBox(height: 4),
                              _buildStreamingIndicator(),
                            ],
                          ],
                        ),
                ),
                if (showTimestamp) ...[
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(message.timestamp),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.gray500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            _buildAvatar(),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: message.isUser 
            ? AppColors.primaryGreen 
            : AppColors.lightGreen,
        shape: BoxShape.circle,
      ),
      child: Icon(
        message.isUser ? Icons.person : Icons.psychology,
        color: message.isUser 
            ? AppColors.white 
            : AppColors.darkGreen,
        size: 18,
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              message.isUser 
                  ? AppColors.white 
                  : AppColors.darkGreen,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Mengetik...',
          style: TextStyle(
            color: message.isUser 
                ? AppColors.white 
                : AppColors.darkGreen,
            fontSize: 12,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildStreamingIndicator() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 8,
          height: 8,
          child: Container(
            decoration: BoxDecoration(
              color: message.isUser 
                  ? AppColors.white.withOpacity(0.7)
                  : AppColors.darkGreen.withOpacity(0.7),
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          'Menulis...',
          style: TextStyle(
            color: message.isUser 
                ? AppColors.white.withOpacity(0.8)
                : AppColors.darkGreen.withOpacity(0.8),
            fontSize: 10,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inMinutes < 1) {
      return 'Baru saja';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m yang lalu';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h yang lalu';
    } else {
      return '${timestamp.day}/${timestamp.month} ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }
}
