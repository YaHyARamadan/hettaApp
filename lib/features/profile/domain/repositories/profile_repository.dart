import 'dart:typed_data';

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

  /// Uploads [bytes] as the profile photo and returns the new photo's URL.
  Future<Either<Failure, String>> changeAvatar(
    Uint8List bytes, {
    required String extension,
  });
}
