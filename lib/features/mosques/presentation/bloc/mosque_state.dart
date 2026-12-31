part of 'mosque_bloc.dart';

abstract class MosqueState extends Equatable {
  const MosqueState();
}

class MosqueInitial extends MosqueState {
  const MosqueInitial();

  @override
  List<Object?> get props => [];
}

class MosqueLoading extends MosqueState {
  const MosqueLoading();

  @override
  List<Object?> get props => [];
}

class MosqueLoaded extends MosqueState {
  final List<MosqueEntity> mosques;

  const MosqueLoaded(this.mosques);

  @override
  List<Object?> get props => [mosques];
}

class MosqueEmpty extends MosqueState {
  const MosqueEmpty();

  @override
  List<Object?> get props => [];
}

class MosqueError extends MosqueState {
  final String message;

  const MosqueError(this.message);

  @override
  List<Object?> get props => [message];
}

class MosqueAdded extends MosqueState {
  const MosqueAdded();

  @override
  List<Object?> get props => [];
}

class RatingSubmitted extends MosqueState {
  const RatingSubmitted();

  @override
  List<Object?> get props => [];
}
