class TutorialModel {
  final int id;
  final String title;
  final String description;
  final String content;
  final String? image;
  final String? videoUrl;
  final int durationMinutes;
  final String difficultyLevel;
  final List<String> tags;
  final bool isPublished;
  final int viewsCount;
  final String createdAt;
  final String updatedAt;

  TutorialModel({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    this.image,
    this.videoUrl,
    required this.durationMinutes,
    required this.difficultyLevel,
    required this.tags,
    required this.isPublished,
    required this.viewsCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TutorialModel.fromJson(Map<String, dynamic> json) {
    return TutorialModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      content: json['content'] ?? '',
      image: json['image'],
      videoUrl: json['video_url'],
      durationMinutes: json['duration_minutes'] ?? 0,
      difficultyLevel: json['difficulty_level'] ?? 'beginner',
      tags: List<String>.from(json['tags'] ?? []),
      isPublished: json['is_published'] ?? false,
      viewsCount: json['views_count'] ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'content': content,
      'image': image,
      'video_url': videoUrl,
      'duration_minutes': durationMinutes,
      'difficulty_level': difficultyLevel,
      'tags': tags,
      'is_published': isPublished,
      'views_count': viewsCount,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Get full image URL
  String get imageUrl {
    if (image == null || image!.isEmpty) return '';
    
    // If image already has a full URL (starts with http), return as is
    if (image!.startsWith('http://') || image!.startsWith('https://')) {
      return image!;
    }
    
    // Otherwise, construct full URL with the server base URL
    return 'https://greencure.my.id/storage/${image!}';
  }

  /// Get difficulty level display name
  String get difficultyDisplayName {
    switch (difficultyLevel.toLowerCase()) {
      case 'beginner':
        return 'Pemula';
      case 'intermediate':
        return 'Menengah';
      case 'advanced':
        return 'Lanjutan';
      default:
        return 'Pemula';
    }
  }

  /// Get formatted duration
  String get formattedDuration {
    if (durationMinutes < 60) {
      return '${durationMinutes} menit';
    } else {
      final hours = durationMinutes ~/ 60;
      final minutes = durationMinutes % 60;
      if (minutes == 0) {
        return '${hours} jam';
      } else {
        return '${hours} jam ${minutes} menit';
      }
    }
  }
}
