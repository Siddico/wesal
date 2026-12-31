import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wassal/core/utils/geohash.dart';
import 'package:wassal/features/mosques/data/models/mosque_model_helpers.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

class MosqueModel extends MosqueEntity {
  const MosqueModel({
    required super.id, required super.name, required super.city,
    required super.location, required super.latitude, required super.longitude,
    super.geohash, super.rating = 0.0, super.ratingSum = 0.0, super.ratingsCount = 0,
    super.verificationCount = 0, super.lastVerifiedAt, super.repeatedDua = false,
    super.duaRepetition = DuaRepetition.never, super.rakahCount, super.imamName,
    super.amenities = const [], super.notes, super.detailedAddress, super.formattedAddress,
    super.status = MosqueStatus.pending, super.rejectionReason, required super.createdBy,
    super.creatorName, required super.createdAt, super.updatedAt, super.images,
  });

  factory MosqueModel.fromJson(Map<String, dynamic> json) {
    final location = parseMosqueLocation(json);
    final rating = (json['rating'] as num?)?.toDouble() ?? 0.0;
    final ratingsCount = (json['ratingsCount'] as num?)?.toInt() ?? 0;
    final dua = parseMosqueDua(json['duaRepetition']);
    return MosqueModel(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'مسجد',
      city: (json['city'] as String?) ?? '',
      location: location,
      latitude: location.latitude,
      longitude: location.longitude,
      geohash: (json['geohash'] as String?) ?? GeoHash.encode(location.latitude, location.longitude),
      rating: rating,
      ratingSum: (json['ratingSum'] as num?)?.toDouble() ?? (rating * ratingsCount),
      ratingsCount: ratingsCount,
      verificationCount: (json['verificationCount'] as num?)?.toInt() ?? 0,
      lastVerifiedAt: parseMosqueDate(json['lastVerifiedAt']),
      repeatedDua: (json['repeatedDua'] as bool?) ?? (dua != DuaRepetition.never),
      duaRepetition: dua,
      rakahCount: (json['rakahCount'] as num?)?.toInt(),
      imamName: json['imamName'] as String?,
      amenities: json['amenities'] is List ? (json['amenities'] as List).whereType<String>().toList() : const [],
      notes: json['notes'] as String?,
      detailedAddress: json['detailedAddress'] as String?,
      formattedAddress: json['formattedAddress'] as String?,
      status: parseMosqueStatus(json['status']),
      rejectionReason: json['rejectionReason'] as String?,
      createdBy: (json['createdBy'] as String?) ?? '',
      creatorName: json['creatorName'] as String?,
      createdAt: parseMosqueDate(json['createdAt']) ?? DateTime.now(),
      updatedAt: parseMosqueDate(json['updatedAt']),
      images: json['images'] is List ? (json['images'] as List).whereType<String>().toList() : const [],
    );
  }

  factory MosqueModel.fromEntity(MosqueEntity e) => MosqueModel(
        id: e.id, name: e.name, city: e.city, location: e.location,
        latitude: e.latitude, longitude: e.longitude,
        geohash: e.geohash ?? GeoHash.encode(e.latitude, e.longitude),
        rating: e.rating, ratingSum: e.ratingSum, ratingsCount: e.ratingsCount,
        verificationCount: e.verificationCount, lastVerifiedAt: e.lastVerifiedAt,
        repeatedDua: e.duaRepetition != DuaRepetition.never, duaRepetition: e.duaRepetition,
        rakahCount: e.rakahCount, imamName: e.imamName, amenities: e.amenities,
        notes: e.notes, detailedAddress: e.detailedAddress, formattedAddress: e.formattedAddress,
        status: e.status, rejectionReason: e.rejectionReason, createdBy: e.createdBy,
        creatorName: e.creatorName, createdAt: e.createdAt, updatedAt: e.updatedAt, images: e.images,
      );

  /// Full creation payload (strictly matches firestore.rules).
  /// Non-admin creates MUST remain `'pending'`; only Super Admin may pass [allowApproved].
  Map<String, dynamic> toCreateJson({bool allowApproved = false}) => {
        'id': id,
        ...buildMosqueContentPayload(
          this,
          status: (allowApproved && status == MosqueStatus.approved) ? 'approved' : 'pending',
        ),
        'rating': 0.0,
        'ratingSum': 0.0,
        'ratingsCount': 0,
        'verificationCount': 0,
        'createdBy': createdBy,
        'creatorName': emptyToNull(creatorName, maxLen: 100) ?? 'مستخدم',
        'createdAt': FieldValue.serverTimestamp(),
      };

  /// Content-only payload for creator edits (preserves immutable stats/ownership).
  Map<String, dynamic> toCreatorUpdateJson() => buildMosqueContentPayload(this);

  Map<String, dynamic> toJson() => toCreateJson();
}
