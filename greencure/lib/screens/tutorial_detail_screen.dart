import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_colors.dart';
import '../models/tutorial_model.dart';

class TutorialDetailScreen extends StatefulWidget {
  final TutorialModel tutorial;

  const TutorialDetailScreen({super.key, required this.tutorial});

  @override
  State<TutorialDetailScreen> createState() => _TutorialDetailScreenState();
}

class _TutorialDetailScreenState extends State<TutorialDetailScreen> {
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
        title: Text(
          widget.tutorial.title,
          style: const TextStyle(
            color: AppColors.darkGreen,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: AppColors.darkGreen),
            onPressed: () => _shareTutorial(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero image
            if (widget.tutorial.imageUrl.isNotEmpty)
              Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.3,
                constraints: const BoxConstraints(
                  minHeight: 200,
                  maxHeight: 400,
                ),
                child: CachedNetworkImage(
                  imageUrl: widget.tutorial.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: AppColors.gray200,
                    child: const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primaryGreen,
                        ),
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: AppColors.gray200,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error, color: AppColors.gray400, size: 48),
                        SizedBox(height: 8),
                        Text(
                          'Gagal memuat gambar',
                          style: TextStyle(
                            color: AppColors.gray400,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    widget.tutorial.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkGreen,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 12),

                  // Tutorial info badges
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.primaryGreen.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          widget.tutorial.difficultyDisplayName,
                          style: const TextStyle(
                            color: AppColors.primaryGreen,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.infoBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.infoBlue.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 14,
                              color: AppColors.infoBlue,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.tutorial.formattedDuration,
                              style: const TextStyle(
                                color: AppColors.infoBlue,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.visibility,
                              size: 16,
                              color: AppColors.gray500,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.tutorial.viewsCount} views',
                              style: const TextStyle(
                                color: AppColors.gray500,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Description
                  Text(
                    'Deskripsi',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.tutorial.description,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.gray700,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Content/Steps
                  Text(
                    'Langkah-langkah',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.gray200),
                    ),
                    child: Text(
                      widget.tutorial.content,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.gray700,
                        height: 1.6,
                      ),
                    ),
                  ),

                  // Video section (if available)
                  if (widget.tutorial.videoUrl != null &&
                      widget.tutorial.videoUrl!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'Video Tutorial',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => _openVideoUrl(widget.tutorial.videoUrl!),
                      child: Container(
                        width: double.infinity,
                        height: MediaQuery.of(context).size.height * 0.2,
                        constraints: const BoxConstraints(
                          minHeight: 150,
                          maxHeight: 250,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.gray200,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.gray300),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.play_circle_outline,
                              size: 48,
                              color: AppColors.primaryGreen,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Video Tutorial',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkGreen,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Tap untuk membuka video',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.gray500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  // Tags section
                  if (widget.tutorial.tags.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'Tags',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.tutorial.tags
                          .map(
                            (tag) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryGreen.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.primaryGreen.withOpacity(
                                    0.3,
                                  ),
                                ),
                              ),
                              child: Text(
                                tag,
                                style: const TextStyle(
                                  color: AppColors.primaryGreen,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Additional info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.gray200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informasi Tutorial',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          'Durasi',
                          widget.tutorial.formattedDuration,
                          Icons.access_time,
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          'Tingkat Kesulitan',
                          widget.tutorial.difficultyDisplayName,
                          Icons.trending_up,
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          'Dibuat',
                          _formatDate(widget.tutorial.createdAt),
                          Icons.calendar_today,
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          'Diperbarui',
                          _formatDate(widget.tutorial.updatedAt),
                          Icons.update,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.gray500),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.gray500,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(fontSize: 14, color: AppColors.gray700),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  void _shareTutorial(BuildContext context) {
    final shareText =
        '''
${widget.tutorial.title}

${widget.tutorial.description}

Durasi: ${widget.tutorial.formattedDuration}
Tingkat Kesulitan: ${widget.tutorial.difficultyDisplayName}
${widget.tutorial.tags.isNotEmpty ? 'Tags: ${widget.tutorial.tags.join(', ')}' : ''}

Lihat tutorial lengkap di aplikasi ObatHerbal.
''';

    Share.share(shareText);
  }

  /// Opens the video URL in external app or browser
  Future<void> _openVideoUrl(String videoUrl) async {
    try {
      // Ensure the URL is properly formatted
      String url = videoUrl;

      // If it's a YouTube URL without protocol, add https
      if (url.startsWith('www.youtube.com') || url.startsWith('youtube.com')) {
        url = 'https://$url';
      }

      // If it's a YouTube short URL, convert to full URL
      if (url.contains('youtu.be/')) {
        final videoId = url.split('youtu.be/')[1].split('?')[0];
        url = 'https://www.youtube.com/watch?v=$videoId';
      }

      final Uri uri = Uri.parse(url);

      // Try different launch modes in order of preference
      bool launched = false;

      // First try: External application (preferred for YouTube)
      if (await canLaunchUrl(uri)) {
        try {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          launched = true;
        } catch (e) {
          print('External application launch failed: $e');
        }
      }

      // Second try: Platform default
      if (!launched && await canLaunchUrl(uri)) {
        try {
          await launchUrl(uri, mode: LaunchMode.platformDefault);
          launched = true;
        } catch (e) {
          print('Platform default launch failed: $e');
        }
      }

      // Third try: External non-browser application
      if (!launched && await canLaunchUrl(uri)) {
        try {
          await launchUrl(uri, mode: LaunchMode.externalNonBrowserApplication);
          launched = true;
        } catch (e) {
          print('External non-browser launch failed: $e');
        }
      }

      // Fourth try: In-app web view (fallback)
      if (!launched) {
        try {
          await launchUrl(uri, mode: LaunchMode.inAppWebView);
          launched = true;
        } catch (e) {
          print('In-app web view launch failed: $e');
        }
      }

      if (!launched) {
        _showErrorSnackBar(
          'Tidak dapat membuka video. Pastikan ada aplikasi browser yang terinstall.',
        );
      }
    } catch (e) {
      _showErrorSnackBar('Gagal membuka video: ${e.toString()}');
    }
  }

  /// Shows error message to user
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }
}
