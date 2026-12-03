import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/utils/validators.dart';
import 'package:hetta/features/profile/domain/entities/user_profile.dart';
import 'package:hetta/features/profile/domain/repositories/profile_repository.dart';
import 'package:hetta/features/profile/domain/usecases/profile_usecases.dart';
import 'package:hetta/features/profile/presentation/edit_profile/cubit/edit_profile_cubit.dart';
import 'package:hetta/features/profile/presentation/edit_profile/cubit/edit_profile_state.dart';
import 'package:hetta/features/profile/presentation/profile/cubit/profile_cubit.dart';

const UserProfile _profile = UserProfile(
  id: 'u1',
  fullName: 'Yahya Ramadan',
  email: 'yahya@hetta.com',
  phone: '01012345678',
);

final class _FakeProfiles implements ProfileRepository {
  _FakeProfiles({
    this.get = const Right(_profile),
    this.update,
    this.avatar = const Right('https://example.test/new.jpg'),
  });

  final Either<Failure, UserProfile> get;
  final Either<Failure, UserProfile>? update;
  final Either<Failure, String> avatar;
  ({String name, String phone})? saved;

  @override
  Future<Either<Failure, UserProfile>> getProfile() async => get;

  @override
  Future<Either<Failure, UserProfile>> updateProfile({
    required String fullName,
    required String phone,
  }) async {
    saved = (name: fullName, phone: phone);
    return update ?? Right(_profile.copyWith(fullName: fullName, phone: phone));
  }

  @override
  Future<Either<Failure, String>> changeAvatar(
    Uint8List bytes, {
    required String extension,
  }) async => avatar;
}

EditProfileCubit _edit(_FakeProfiles repository) => EditProfileCubit(
  GetProfileUseCase(repository),
  UpdateProfileUseCase(repository),
  ChangeAvatarUseCase(repository),
);

void main() {
  group('ProfileCubit', () {
    test('load shows the profile', () async {
      final cubit = ProfileCubit(
        GetProfileUseCase(_FakeProfiles()),
        logout: () async {},
      );
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state, const Loaded<UserProfile>(_profile));
    });

    test('a failed load reports the failure', () async {
      final cubit = ProfileCubit(
        GetProfileUseCase(
          _FakeProfiles(get: const Left(NetworkFailure('offline'))),
        ),
        logout: () async {},
      );
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state, isA<LoadFailed<UserProfile>>());
    });

    test('logOut ends the session', () async {
      bool loggedOut = false;
      final cubit = ProfileCubit(
        GetProfileUseCase(_FakeProfiles()),
        logout: () async => loggedOut = true,
      );
      addTearDown(cubit.close);

      await cubit.logOut();

      expect(loggedOut, isTrue);
    });
  });

  group('EditProfileCubit', () {
    test('load fills the form from the profile', () async {
      final cubit = _edit(_FakeProfiles());
      addTearDown(cubit.close);

      await cubit.load();

      final state = cubit.state as EditProfileReady;
      expect(state.fullName, 'Yahya Ramadan');
      expect(state.phone, '01012345678');
    });

    test('an empty name is rejected and nothing is saved', () async {
      final repository = _FakeProfiles();
      final cubit = _edit(repository);
      addTearDown(cubit.close);
      await cubit.load();

      cubit.changeName('   ');
      await cubit.save();

      final state = cubit.state as EditProfileReady;
      expect(state.nameError, ValidationError.requiredField);
      expect(repository.saved, isNull);
    });

    test('an invalid phone is rejected, but a blank one is allowed', () async {
      final repository = _FakeProfiles();
      final cubit = _edit(repository);
      addTearDown(cubit.close);
      await cubit.load();

      cubit.changePhone('123');
      await cubit.save();
      expect(
        (cubit.state as EditProfileReady).phoneError,
        ValidationError.invalidPhone,
      );

      cubit.changePhone('');
      await cubit.save();
      expect((cubit.state as EditProfileReady).saved, isTrue);
    });

    test('save sends the trimmed name and the normalized phone', () async {
      final repository = _FakeProfiles();
      final cubit = _edit(repository);
      addTearDown(cubit.close);
      await cubit.load();

      cubit
        ..changeName('  Yahya R  ')
        ..changePhone('0101 234 5678');
      await cubit.save();

      expect(repository.saved, (name: 'Yahya R', phone: '+201012345678'));
      expect((cubit.state as EditProfileReady).saved, isTrue);
    });

    test('a failed save keeps the form and reports it', () async {
      final cubit = _edit(
        _FakeProfiles(update: const Left(ServerFailure('down'))),
      );
      addTearDown(cubit.close);
      await cubit.load();

      await cubit.save();

      final state = cubit.state as EditProfileReady;
      expect(state.saveFailure, const ServerFailure('down'));
      expect(state.isSaving, isFalse);
      expect(state.saved, isFalse);
    });
  });

  group('EditProfileCubit photo', () {
    test('a new photo replaces the profile photo', () async {
      final cubit = _edit(_FakeProfiles());
      addTearDown(cubit.close);
      await cubit.load();

      await cubit.changePhoto(Uint8List.fromList([1, 2, 3]), extension: 'jpg');

      final EditProfileReady state = cubit.state as EditProfileReady;
      expect(state.profile.avatarUrl, 'https://example.test/new.jpg');
      expect(state.isUploadingPhoto, isFalse);
    });

    test('a failed upload keeps the old photo and reports it', () async {
      final cubit = _edit(
        _FakeProfiles(avatar: const Left(ServerFailure('storage'))),
      );
      addTearDown(cubit.close);
      await cubit.load();

      await cubit.changePhoto(Uint8List.fromList([1]), extension: 'png');

      final EditProfileReady state = cubit.state as EditProfileReady;
      expect(state.profile.avatarUrl, isEmpty);
      expect(state.saveFailure, isA<ServerFailure>());
      expect(state.isUploadingPhoto, isFalse);
    });
  });
}
