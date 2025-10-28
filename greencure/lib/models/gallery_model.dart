class GalleryModel {
  final int id;
  final String title;
  final String description;
  final String image;
  final String? imageAlt;
  final String category;
  final List<String> tags;
  final bool isPublished;
  final int viewsCount;
  final String createdAt;
  final String updatedAt;

  GalleryModel({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    this.imageAlt,
    required this.category,
    required this.tags,
    required this.isPublished,
    required this.viewsCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory GalleryModel.fromJson(Map<String, dynamic> json) {
    return GalleryModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      imageAlt: json['image_alt'],
      category: json['category'] ?? '',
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
      'image': image,
      'image_alt': imageAlt,
      'category': category,
      'tags': tags,
      'is_published': isPublished,
      'views_count': viewsCount,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Get full image URL
  String get imageUrl {
    if (image.isEmpty) return '';
    
    // If image already has a full URL (starts with http), return as is
    if (image.startsWith('http://') || image.startsWith('https://')) {
      return image;
    }
    
    // Otherwise, construct full URL with the server base URL
    return 'https://greencure.my.id/storage/$image';
  }

  /// Get category display name
  String get categoryDisplayName {
    switch (category.toLowerCase()) {
      case 'plants':
        return 'Tanaman';
      case 'recipes':
        return 'Resep';
      case 'tutorials':
        return 'Tutorial';
      default:
        return category;
    }
  }
}
