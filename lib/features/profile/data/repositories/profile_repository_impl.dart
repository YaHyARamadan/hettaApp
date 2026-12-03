import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:hetta/features/profile/domain/entities/user_profile.dart';
import 'package:hetta/features/profile/domain/repositories/profile_repository.dart';

final class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._dataSource);

  final ProfileRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, UserProfile>> getProfile() =>
      guardRequest(_dataSource.getProfile);

  @override
  Future<Either<Failure, UserProfile>> updateProfile({
    required String fullName,
    required String phone,
  }) => guardRequest(
    () => _dataSource.updateProfile(fullName: fullName, phone: phone),
  );

  @override
  Future<Either<Failure, String>> changeAvatar(
    Uint8List bytes, {
    required String extension,
  }) =>
      guardRequest(() => _dataSource.changeAvatar(bytes, extension: extension));
}
