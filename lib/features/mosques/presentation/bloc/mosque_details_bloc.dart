import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/domain/usecases/get_mosque_details.dart';
import 'package:wassal/features/mosques/domain/usecases/submit_rating.dart';

part 'mosque_details_event.dart';
part 'mosque_details_state.dart';

class MosqueDetailsBloc extends Bloc<MosqueDetailsEvent, MosqueDetailsState> {
  final GetMosqueDetails getMosqueDetails;
  final SubmitRating submitRating;

  MosqueDetailsBloc({
    required this.getMosqueDetails,
    required this.submitRating,
  }) : super(const MosqueDetailsInitial()) {
    on<GetMosqueDetailsEvent>(_onGetMosqueDetails);
    on<SubmitMosqueRatingEvent>(_onSubmitRating);
  }

  Future<void> _onGetMosqueDetails(
    GetMosqueDetailsEvent event,
    Emitter<MosqueDetailsState> emit,
  ) async {
    emit(const MosqueDetailsLoading());
    final result = await getMosqueDetails(event.mosqueId);
    result.fold(
      (failure) => emit(MosqueDetailsError(failure.message)),
      (mosque) => emit(MosqueDetailsLoaded(mosque)),
    );
  }

  Future<void> _onSubmitRating(
    SubmitMosqueRatingEvent event,
    Emitter<MosqueDetailsState> emit,
  ) async {
    final result = await submitRating(
      event.mosqueId,
      event.rating,
      event.userId,
    );
    result.fold(
      (failure) => emit(MosqueDetailsError(failure.message)),
      (_) => emit(const MosqueRatingSubmitted()),
    );
  }
}
