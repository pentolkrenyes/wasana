/// DTO item galeri publik WASANA (`GET /api/v1/gallery`).
class GalleryItemModel {
  const GalleryItemModel({
    required this.id,
    required this.title,
    this.description,
    this.category,
    this.imageUrl,
    this.isPlaceholder = true,
    this.placeholderNote,
    this.createdAt,
  });

  final int id;
  final String title;
  final String? description;
  final String? category;
  final String? imageUrl;
  final bool isPlaceholder;
  final String? placeholderNote;
  final String? createdAt;

  factory GalleryItemModel.fromJson(Map<String, dynamic> json) {
    return GalleryItemModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      category: json['category']?.toString(),
      imageUrl: json['image_url']?.toString(),
      isPlaceholder: json['is_placeholder'] == null
          ? json['image_url'] == null
          : json['is_placeholder'] == true,
      placeholderNote: json['placeholder_note']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
