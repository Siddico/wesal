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

String? emptyToNull(String? v, {int? maxLen}) {
  if (v == null) return null;
  final trimmed = v.trim();
  if (trimmed.isEmpty) return null;
  if (maxLen != null && trimmed.length > maxLen) {
    return trimmed.substring(0, maxLen);
  }
  return trimmed;
}

String _cap(String v, int maxLen) {
  final trimmed = v.trim();
  return trimmed.length > maxLen ? trimmed.substring(0, maxLen) : trimmed;
}

Map<String, dynamic> buildMosqueContentPayload(MosqueEntity m, {String status = 'pending'}) {
  final hash = m.geohash ?? GeoHash.encode(m.latitude, m.longitude);
  final safeRakah = (m.rakahCount == 8 || m.rakahCount == 20) ? m.rakahCount : null;
  final safeAmenities = m.amenities.length > 10 ? m.amenities.sublist(0, 10) : m.amenities;
  return {
    'name': _cap(m.name, 120),
    'city': _cap(m.city, 80),
    'location': m.location,
    'latitude': m.latitude,
    'longitude': m.longitude,
    'geohash': _cap(hash, 20),
    'repeatedDua': m.duaRepetition != DuaRepetition.never,
    'duaRepetition': m.duaRepetition.name,
    'rakahCount': safeRakah,
    'imamName': emptyToNull(m.imamName, maxLen: 100),
    'amenities': safeAmenities,
    'notes': emptyToNull(m.notes, maxLen: 1000),
    'detailedAddress': emptyToNull(m.detailedAddress, maxLen: 300),
    'formattedAddress': emptyToNull(m.formattedAddress, maxLen: 300),
    'status': status,
    'updatedAt': FieldValue.serverTimestamp(),
    'images': m.images ?? const [],
  };
}
