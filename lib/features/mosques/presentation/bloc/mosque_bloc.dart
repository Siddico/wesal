import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wassal/core/utils/geohash.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/domain/usecases/get_nearby_mosques.dart';
import 'package:wassal/features/mosques/domain/usecases/add_mosque.dart';
import 'package:wassal/features/mosques/domain/usecases/submit_rating.dart';

part 'mosque_event.dart';
part 'mosque_state.dart';

class MosqueBloc extends Bloc<MosqueEvent, MosqueState> {
  final GetNearbyMosques getNearbyMosques;
  final AddMosque addMosque;
  final SubmitRating submitRating;

  MosqueBloc({
    required this.getNearbyMosques,
    required this.addMosque,
    required this.submitRating,
  }) : super(const MosqueInitial()) {
    on<GetNearbyMosquesEvent>(_onGetNearbyMosques);
    on<AddMosqueEvent>(_onAddMosque);
    on<SubmitRatingEvent>(_onSubmitRating);
  }

  Future<void> _onGetNearbyMosques(
    GetNearbyMosquesEvent event,
    Emitter<MosqueState> emit,
  ) async {
    emit(const MosqueLoading());
    final result = await getNearbyMosques(
      event.latitude,
      event.longitude,
      event.radiusKm,
    );
    result.fold(
      (failure) => emit(MosqueError(failure.message)),
      (mosques) => emit(MosqueLoaded(mosques)),
    );
  }

  Future<void> _onAddMosque(
    AddMosqueEvent event,
    Emitter<MosqueState> emit,
  ) async {
    emit(const MosqueLoading());

    final effectiveDua =
        event.repeatedDua ? event.duaRepetition : DuaRepetition.never;

    final mosque = MosqueEntity(
      id: const Uuid().v4(),
      name: event.name.trim(),
      city: event.city.trim(),
      location: GeoPoint(event.latitude, event.longitude),
      latitude: event.latitude,
      longitude: event.longitude,
      geohash: GeoHash.encode(event.latitude, event.longitude),
      repeatedDua: effectiveDua != DuaRepetition.never,
      duaRepetition: effectiveDua,
      rakahCount: event.rakahCount,
      amenities: event.amenities,
      notes: event.notes?.trim(),
      detailedAddress: event.detailedAddress?.trim(),
      formattedAddress: event.formattedAddress?.trim(),
      status: event.publishImmediately ? MosqueStatus.approved : MosqueStatus.pending,
      createdBy: event.userId,
      creatorName: event.creatorName?.trim(),
      createdAt: DateTime.now(),
    );

    final result = await addMosque(mosque);
    result.fold(
      (failure) => emit(MosqueError(failure.message)),
      (_) => emit(const MosqueAdded()),
    );
  }

  Future<void> _onSubmitRating(
    SubmitRatingEvent event,
    Emitter<MosqueState> emit,
  ) async {
    final result = await submitRating(
      event.mosqueId,
      event.rating,
      event.userId,
    );
    result.fold(
      (failure) => emit(MosqueError(failure.message)),
      (_) => emit(const RatingSubmitted()),
    );
  }
}
