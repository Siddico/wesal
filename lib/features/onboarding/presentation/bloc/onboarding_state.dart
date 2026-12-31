part of 'onboarding_bloc.dart';

abstract class OnboardingState extends Equatable {
  const OnboardingState();
}

class OnboardingInitial extends OnboardingState {
  const OnboardingInitial();

  @override
  List<Object?> get props => [];
}

class OnboardingPage extends OnboardingState {
  final int pageIndex;

  const OnboardingPage(this.pageIndex);

  @override
  List<Object?> get props => [pageIndex];
}

class OnboardingCompleted extends OnboardingState {
  const OnboardingCompleted();

  @override
  List<Object?> get props => [];
}
