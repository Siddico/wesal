import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wassal/core/utils/geohash.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

DateTime? parseMosqueDate(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is String) return DateTime.tryParse(value);
  return null;
}

GeoPoint parseMosqueLocation(Map<String, dynamic> json) {
  final loc = json['location'];
  if (loc is GeoPoint) return loc;
  return GeoPoint(
    (json['latitude'] as num?)?.toDouble() ?? 0.0,
    (json['longitude'] as num?)?.toDouble() ?? 0.0,
  );
}

DuaRepetition parseMosqueDua(dynamic value) => value is String
    ? DuaRepetition.values.firstWhere((e) => e.name == value, orElse: () => DuaRepetition.never)
    : DuaRepetition.never;

MosqueStatus parseMosqueStatus(dynamic value) => value is String
    ? MosqueStatus.values.firstWhere((e) => e.name == value, orElse: () => MosqueStatus.pending)
    : MosqueStatus.pending;

String? emptyToNull(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();

Map<String, dynamic> buildMosqueContentPayload(MosqueEntity m) {
  final hash = m.geohash ?? GeoHash.encode(m.latitude, m.longitude);
  return {
    'name': m.name.trim(),
    'city': m.city.trim(),
    'location': m.location,
    'latitude': m.latitude,
    'longitude': m.longitude,
    'geohash': hash,
    'repeatedDua': m.duaRepetition != DuaRepetition.never,
    'duaRepetition': m.duaRepetition.name,
    'rakahCount': m.rakahCount,
    'imamName': emptyToNull(m.imamName),
    'amenities': m.amenities,
    'notes': emptyToNull(m.notes),
    'detailedAddress': emptyToNull(m.detailedAddress),
    'formattedAddress': emptyToNull(m.formattedAddress),
    'status': 'pending',
    'updatedAt': FieldValue.serverTimestamp(),
    'images': m.images ?? const [],
  };
}
