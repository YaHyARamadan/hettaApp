import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/profile/domain/entities/user_profile.dart';

abstract interface class ProfileRepository {
  Future<Either<Failure, UserProfile>> getProfile();

  /// Saves the name and phone, and returns the updated profile.
  Future<Either<Failure, UserProfile>> updateProfile({
    required String fullName,
    required String phone,
  });
}
