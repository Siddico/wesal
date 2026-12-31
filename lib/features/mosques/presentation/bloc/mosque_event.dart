part of 'mosque_bloc.dart';

abstract class MosqueEvent extends Equatable {
  const MosqueEvent();
}

class GetNearbyMosquesEvent extends MosqueEvent {
  final double latitude;
  final double longitude;
  final double radiusKm;

  const GetNearbyMosquesEvent({
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
  });

  @override
  List<Object?> get props => [latitude, longitude, radiusKm];
}

class AddMosqueEvent extends MosqueEvent {
  final String name;
  final String city;
  final double latitude;
  final double longitude;
  final bool repeatedDua;
  final DuaRepetition duaRepetition;
  final int? rakahCount;
  final List<String> amenities;
  final String? notes;
  final String? detailedAddress;
  final String? formattedAddress;
  final String userId;
  final String? creatorName;
  final bool publishImmediately;

  const AddMosqueEvent({
    required this.name,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.repeatedDua,
    required this.duaRepetition,
    this.rakahCount,
    this.amenities = const [],
    this.notes,
    this.detailedAddress,
    this.formattedAddress,
    required this.userId,
    this.creatorName,
    this.publishImmediately = false,
  });

  @override
  List<Object?> get props => [
        name,
        city,
        latitude,
        longitude,
        repeatedDua,
        duaRepetition,
        rakahCount,
        amenities,
        notes,
        detailedAddress,
        formattedAddress,
        userId,
        creatorName,
        publishImmediately,
      ];
}

class SubmitRatingEvent extends MosqueEvent {
  final String mosqueId;
  final double rating;
  final String userId;

  const SubmitRatingEvent({
    required this.mosqueId,
    required this.rating,
    required this.userId,
  });

  @override
  List<Object?> get props => [mosqueId, rating, userId];
}
