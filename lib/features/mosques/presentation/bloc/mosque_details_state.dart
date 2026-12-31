part of 'mosque_details_bloc.dart';

abstract class MosqueDetailsState extends Equatable {
  const MosqueDetailsState();
}

class MosqueDetailsInitial extends MosqueDetailsState {
  const MosqueDetailsInitial();

  @override
  List<Object?> get props => [];
}

class MosqueDetailsLoading extends MosqueDetailsState {
  const MosqueDetailsLoading();

  @override
  List<Object?> get props => [];
}

class MosqueDetailsLoaded extends MosqueDetailsState {
  final MosqueEntity mosque;

  const MosqueDetailsLoaded(this.mosque);

  @override
  List<Object?> get props => [mosque];
}

class MosqueDetailsError extends MosqueDetailsState {
  final String message;

  const MosqueDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}

class MosqueRatingSubmitted extends MosqueDetailsState {
  const MosqueRatingSubmitted();

  @override
  List<Object?> get props => [];
}
