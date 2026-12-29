/// Role akun resmi WASANA sesuai backend (`admin` dan `customer`).
enum UserRole {
  customer('customer', 'Calon Pengantin'),
  admin('admin', 'Admin');

  const UserRole(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static UserRole fromApiValue(String? raw) {
    final normalized = raw?.trim().toLowerCase() ?? '';
    return normalized == 'admin' ? UserRole.admin : UserRole.customer;
  }
}

/// DTO pengguna terautentikasi dari endpoint auth, profile, dan admin.
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.email,
    this.roleLabel,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String name;
  final String phone;
  final String? email;
  final UserRole role;
  final String? roleLabel;
  final String? createdAt;
  final String? updatedAt;

  bool get isAdmin => role == UserRole.admin;
  bool get isCustomer => role == UserRole.customer;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final role = UserRole.fromApiValue(json['role']?.toString());
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString(),
      role: role,
      roleLabel: json['role_label']?.toString() ?? role.label,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'role': role.apiValue,
      'role_label': roleLabel ?? role.label,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? phone,
    String? email,
    UserRole? role,
    String? roleLabel,
    String? createdAt,
    String? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      role: role ?? this.role,
      roleLabel: roleLabel ?? this.roleLabel,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
