import 'package:get_it/get_it.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/features/onboarding/presentation/onboarding/cubit/onboarding_cubit.dart';

void registerOnboardingFeature(GetIt getIt) {
  getIt.registerFactory(() => OnboardingCubit(getIt<LocalStorage>()));
}
