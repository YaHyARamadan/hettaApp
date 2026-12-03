import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/profile/domain/entities/user_profile.dart';
import 'package:hetta/features/profile/domain/repositories/profile_repository.dart';

class GetProfileUseCase {
  const GetProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Either<Failure, UserProfile>> call() => _repository.getProfile();
}

class UpdateProfileUseCase {
  const UpdateProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Either<Failure, UserProfile>> call({
    required String fullName,
    required String phone,
  }) => _repository.updateProfile(fullName: fullName, phone: phone);
}

class ChangeAvatarUseCase {
  const ChangeAvatarUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Either<Failure, String>> call(
    Uint8List bytes, {
    required String extension,
  }) => _repository.changeAvatar(bytes, extension: extension);
}
