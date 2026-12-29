/// Item fasilitas paket WASANA (`package_features`).
class PackageFeatureModel {
  const PackageFeatureModel({
    required this.id,
    required this.featureName,
    required this.sortOrder,
  });

  final int id;
  final String featureName;
  final int sortOrder;

  factory PackageFeatureModel.fromJson(Map<String, dynamic> json) {
    return PackageFeatureModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      featureName: json['feature_name']?.toString() ?? '',
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'feature_name': featureName,
      'sort_order': sortOrder,
    };
  }
}
