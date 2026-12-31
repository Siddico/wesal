part of 'onboarding_bloc.dart';

abstract class OnboardingEvent extends Equatable {
  const OnboardingEvent();
}

class SkipOnboardingEvent extends OnboardingEvent {
  const SkipOnboardingEvent();

  @override
  List<Object?> get props => [];
}

class NextOnboardingEvent extends OnboardingEvent {
  final int pageIndex;

  const NextOnboardingEvent(this.pageIndex);

  @override
  List<Object?> get props => [pageIndex];
}

class CompleteOnboardingEvent extends OnboardingEvent {
  const CompleteOnboardingEvent();

  @override
  List<Object?> get props => [];
}
