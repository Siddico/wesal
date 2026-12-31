import 'package:equatable/equatable.dart';

enum UserRole { user, admin }

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? city;
  final String? photoUrl;
  final UserRole role;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  const UserEntity({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.city,
    this.photoUrl,
    this.role = UserRole.user,
    required this.createdAt,
    this.lastLoginAt,
  });

  UserEntity copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? city,
    String? photoUrl,
    UserRole? role,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    phone,
    city,
    photoUrl,
    role,
    createdAt,
    lastLoginAt,
  ];
}
