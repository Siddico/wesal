import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'onboarding_event.dart';
part 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc() : super(const OnboardingInitial()) {
    on<SkipOnboardingEvent>(_onSkip);
    on<NextOnboardingEvent>(_onNext);
    on<CompleteOnboardingEvent>(_onComplete);
  }

  Future<void> _onSkip(
    SkipOnboardingEvent event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(const OnboardingCompleted());
  }

  Future<void> _onNext(
    NextOnboardingEvent event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(OnboardingPage(event.pageIndex));
  }

  Future<void> _onComplete(
    CompleteOnboardingEvent event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(const OnboardingCompleted());
  }
}
