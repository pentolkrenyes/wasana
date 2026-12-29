import 'package_feature_model.dart';

/// DTO paket wedding WASANA untuk API publik maupun admin.
class PackageModel {
  const PackageModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.price,
    required this.crewCount,
    this.description,
    this.imageUrl,
    this.isPlaceholderImage = true,
    this.isActive = true,
    this.bookingsCount,
    this.features = const <PackageFeatureModel>[],
  });

  final int id;
  final String name;
  final String slug;
  final String? description;
  final int price;
  final int crewCount;
  final String? imageUrl;
  final bool isPlaceholderImage;
  final bool isActive;
  final int? bookingsCount;
  final List<PackageFeatureModel> features;

  factory PackageModel.fromJson(Map<String, dynamic> json) {
    final rawFeatures = json['features'];
    final parsedFeatures = <PackageFeatureModel>[];
    if (rawFeatures is List) {
      for (final item in rawFeatures) {
        if (item is Map<String, dynamic>) {
          parsedFeatures.add(PackageFeatureModel.fromJson(item));
        } else if (item is Map) {
          parsedFeatures.add(
            PackageFeatureModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
      parsedFeatures.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }

    return PackageModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString(),
      price: (json['price'] as num?)?.toInt() ?? 0,
      crewCount: (json['crew_count'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url']?.toString(),
      isPlaceholderImage: json['is_placeholder_image'] == null
          ? json['image_url'] == null
          : json['is_placeholder_image'] == true,
      isActive: json['is_active'] == null ? true : json['is_active'] == true,
      bookingsCount: (json['bookings_count'] as num?)?.toInt(),
      features: parsedFeatures,
    );
  }
}
