import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/utils/validators.dart';
import 'package:hetta/features/profile/data/profile_service.dart';
import 'package:hetta/features/profile/domain/entities/user_profile.dart';
import 'package:hetta/features/profile/presentation/edit_profile/cubit/edit_profile_state.dart';

/// ViewModel for the edit profile form: validation and saving.
final class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit() : super(const EditProfileLoading());

  final ProfileService _service = ProfileService();

  Future<void> load() async {
    emit(const EditProfileLoading());
    try {
      final UserProfile profile = await _service.getProfile();
      if (isClosed) return;
      emit(
        EditProfileReady(
          profile: profile,
          fullName: profile.fullName,
          phone: profile.phone,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(EditProfileError(toFailure(error)));
    }
  }

  /// Uploads a new profile photo. The photo is saved at once; the other
  /// fields still wait for "Save changes".
  Future<void> changePhoto(Uint8List bytes, {required String extension}) async {
    final EditProfileState current = state;
    if (current is! EditProfileReady || current.isUploadingPhoto) return;
    emit(current.copyWith(isUploadingPhoto: true));
    try {
      final String url = await _service.changeAvatar(
        bytes,
        extension: extension,
      );
      if (isClosed) return;
      emit(
        current.copyWith(
          isUploadingPhoto: false,
          profile: current.profile.copyWith(avatarUrl: url),
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        current.copyWith(
          isUploadingPhoto: false,
          saveFailure: toFailure(error),
        ),
      );
    }
  }

  void changeName(String value) =>
      _update((state) => state.copyWith(fullName: value));

  void changePhone(String value) =>
      _update((state) => state.copyWith(phone: value));

  Future<void> save() async {
    final EditProfileState current = state;
    if (current is! EditProfileReady || current.isSaving) return;

    final String name = current.fullName.trim();
    final String phone = current.phone.trim();
    final ValidationError? nameError = Validators.validateRequired(name);
    final ValidationError? phoneError = phone.isEmpty
        ? null
        : Validators.validateEgyptPhone(phone);
    if (nameError != null || phoneError != null) {
      emit(current.copyWith(nameError: nameError, phoneError: phoneError));
      return;
    }

    emit(current.copyWith(isSaving: true));
    try {
      await _service.updateProfile(
        fullName: name,
        phone: phone.isEmpty ? '' : Validators.normalizeEgyptPhone(phone)!,
      );
      if (isClosed) return;
      emit(current.copyWith(saved: true));
    } catch (error) {
      if (isClosed) return;
      emit(current.copyWith(saveFailure: toFailure(error)));
    }
  }

  void _update(EditProfileReady Function(EditProfileReady state) change) {
    if (state case final EditProfileReady ready) emit(change(ready));
  }
}
