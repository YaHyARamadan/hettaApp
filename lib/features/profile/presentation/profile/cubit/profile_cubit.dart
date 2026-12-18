import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/profile/data/profile_service.dart';
import 'package:hetta/features/profile/domain/entities/user_profile.dart';

/// ViewModel for the profile tab: the user's profile and signing out.
final class ProfileCubit extends LoadCubit<UserProfile> {
  ProfileCubit();

  final ProfileService _service = ProfileService();

  @override
  Future<UserProfile> request() => _service.getProfile();

  /// Signs out; the router then returns to the login page.
  Future<void> logOut() => AppServices.auth.logout();
}
