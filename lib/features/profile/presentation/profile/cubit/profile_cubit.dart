import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/profile/domain/entities/user_profile.dart';
import 'package:hetta/features/profile/domain/usecases/profile_usecases.dart';

/// ViewModel for the profile tab: the user's profile and signing out.
final class ProfileCubit extends LoadCubit<UserProfile> {
  ProfileCubit(this._getProfile, {required this._logout});

  final GetProfileUseCase _getProfile;
  final Future<void> Function() _logout;

  @override
  Future<Either<Failure, UserProfile>> request() => _getProfile();

  /// Signs out; the router then returns to the login page.
  Future<void> logOut() => _logout();
}
