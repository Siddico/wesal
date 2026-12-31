import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum MosqueStatus { pending, approved, rejected }

enum DuaRepetition { always, sometimes, never }

class MosqueEntity extends Equatable {
  final String id, name, city, createdBy;
  final GeoPoint location;
  final double latitude, longitude, rating, ratingSum;
  final int ratingsCount, verificationCount;
  final int? rakahCount;
  final String? geohash, imamName, notes, detailedAddress, formattedAddress, rejectionReason, creatorName;
  final bool repeatedDua;
  final DuaRepetition duaRepetition;
  final List<String> amenities;
  final List<String>? images;
  final MosqueStatus status;
  final DateTime createdAt;
  final DateTime? lastVerifiedAt, updatedAt;

  const MosqueEntity({
    required this.id, required this.name, required this.city,
    required this.location, required this.latitude, required this.longitude,
    this.geohash, this.rating = 0.0, this.ratingSum = 0.0, this.ratingsCount = 0,
    this.verificationCount = 0, this.lastVerifiedAt, this.repeatedDua = false,
    this.duaRepetition = DuaRepetition.never, this.rakahCount, this.imamName,
    this.amenities = const [], this.notes, this.detailedAddress, this.formattedAddress,
    this.status = MosqueStatus.pending, this.rejectionReason,
    required this.createdBy, this.creatorName, required this.createdAt,
    this.updatedAt, this.images,
  });

  MosqueEntity copyWith({
    String? id, String? name, String? city, GeoPoint? location,
    double? latitude, double? longitude, String? geohash,
    double? rating, double? ratingSum, int? ratingsCount, int? verificationCount,
    DateTime? lastVerifiedAt, bool? repeatedDua, DuaRepetition? duaRepetition,
    int? rakahCount, String? imamName, List<String>? amenities, String? notes,
    String? detailedAddress, String? formattedAddress, MosqueStatus? status,
    String? rejectionReason, String? createdBy, String? creatorName,
    DateTime? createdAt, DateTime? updatedAt, List<String>? images,
  }) =>
      MosqueEntity(
        id: id ?? this.id, name: name ?? this.name, city: city ?? this.city,
        location: location ?? this.location, latitude: latitude ?? this.latitude, longitude: longitude ?? this.longitude,
        geohash: geohash ?? this.geohash, rating: rating ?? this.rating, ratingSum: ratingSum ?? this.ratingSum,
        ratingsCount: ratingsCount ?? this.ratingsCount, verificationCount: verificationCount ?? this.verificationCount,
        lastVerifiedAt: lastVerifiedAt ?? this.lastVerifiedAt, repeatedDua: repeatedDua ?? this.repeatedDua,
        duaRepetition: duaRepetition ?? this.duaRepetition, rakahCount: rakahCount ?? this.rakahCount,
        imamName: imamName ?? this.imamName, amenities: amenities ?? this.amenities, notes: notes ?? this.notes,
        detailedAddress: detailedAddress ?? this.detailedAddress, formattedAddress: formattedAddress ?? this.formattedAddress,
        status: status ?? this.status, rejectionReason: rejectionReason ?? this.rejectionReason,
        createdBy: createdBy ?? this.createdBy, creatorName: creatorName ?? this.creatorName,
        createdAt: createdAt ?? this.createdAt, updatedAt: updatedAt ?? this.updatedAt, images: images ?? this.images,
      );

  @override
  List<Object?> get props => [
        id, name, city, location, latitude, longitude, geohash, rating, ratingSum,
        ratingsCount, verificationCount, lastVerifiedAt, repeatedDua, duaRepetition,
        rakahCount, imamName, amenities, notes, detailedAddress, formattedAddress,
        status, rejectionReason, createdBy, creatorName, createdAt, updatedAt, images,
      ];
}
