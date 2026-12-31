import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wassal/features/auth/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    super.email,
    super.phone,
    super.city,
    super.photoUrl,
    super.role = UserRole.user,
    required super.createdAt,
    super.lastLoginAt,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'مستخدم',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      city: json['city'] as String?,
      photoUrl: json['photoUrl'] as String?,
      role: json['role'] == 'admin' ? UserRole.admin : UserRole.user,
      createdAt: _parseDate(json['createdAt']) ?? DateTime.now(),
      lastLoginAt: _parseDate(json['lastLoginAt']),
    );
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      name: entity.name,
      email: entity.email,
      phone: entity.phone,
      city: entity.city,
      photoUrl: entity.photoUrl,
      role: entity.role,
      createdAt: entity.createdAt,
      lastLoginAt: entity.lastLoginAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'city': city,
      'photoUrl': photoUrl,
      'role': role == UserRole.admin ? 'admin' : 'user',
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
    };
  }
}
