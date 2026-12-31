part of 'mosque_details_bloc.dart';

abstract class MosqueDetailsEvent extends Equatable {
  const MosqueDetailsEvent();
}

class GetMosqueDetailsEvent extends MosqueDetailsEvent {
  final String mosqueId;

  const GetMosqueDetailsEvent(this.mosqueId);

  @override
  List<Object?> get props => [mosqueId];
}

class SubmitMosqueRatingEvent extends MosqueDetailsEvent {
  final String mosqueId;
  final double rating;
  final String userId;

  const SubmitMosqueRatingEvent({
    required this.mosqueId,
    required this.rating,
    required this.userId,
  });

  @override
  List<Object?> get props => [mosqueId, rating, userId];
}
