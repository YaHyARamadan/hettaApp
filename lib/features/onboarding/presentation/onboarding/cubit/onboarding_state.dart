part of 'onboarding_cubit.dart';

/// Where the user is in the onboarding.
final class OnboardingState extends Equatable {
  const OnboardingState({this.pageIndex = 0});

  /// Zero-based index of the page the user is on.
  final int pageIndex;

  OnboardingState copyWith({int? pageIndex}) =>
      OnboardingState(pageIndex: pageIndex ?? this.pageIndex);

  @override
  List<Object?> get props => [pageIndex];
}
