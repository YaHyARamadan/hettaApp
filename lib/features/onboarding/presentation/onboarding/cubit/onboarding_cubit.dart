import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/storage/local_storage.dart';

part 'onboarding_state.dart';

/// Follows the page the user is on and records a finished onboarding.
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._localStorage) : super(const OnboardingState());

  final LocalStorage _localStorage;

  /// Mirrors the page the user has settled on.
  void onPageChanged(int index) => emit(state.copyWith(pageIndex: index));

  /// Marks the onboarding as seen so the app opens on home from now on.
  Future<void> complete() => _localStorage.setOnboardingSeen(true);
}
