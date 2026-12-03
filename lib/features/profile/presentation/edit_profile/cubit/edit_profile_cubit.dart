import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/utils/validators.dart';
import 'package:hetta/features/profile/domain/usecases/profile_usecases.dart';
import 'package:hetta/features/profile/presentation/edit_profile/cubit/edit_profile_state.dart';

/// ViewModel for the edit profile form: validation and saving.
final class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit(this._getProfile, this._updateProfile, this._changeAvatar)
    : super(const EditProfileLoading());

  final GetProfileUseCase _getProfile;
  final UpdateProfileUseCase _updateProfile;
  final ChangeAvatarUseCase _changeAvatar;

  Future<void> load() async {
    emit(const EditProfileLoading());
    final result = await _getProfile();
    if (isClosed) return;
    result.fold(
      (failure) => emit(EditProfileError(failure)),
      (profile) => emit(
        EditProfileReady(
          profile: profile,
          fullName: profile.fullName,
          phone: profile.phone,
        ),
      ),
    );
  }

  /// Uploads a new profile photo. The photo is saved at once; the other
  /// fields still wait for "Save changes".
  Future<void> changePhoto(Uint8List bytes, {required String extension}) async {
    final EditProfileState current = state;
    if (current is! EditProfileReady || current.isUploadingPhoto) return;
    emit(current.copyWith(isUploadingPhoto: true));
    final result = await _changeAvatar(bytes, extension: extension);
    if (isClosed) return;
    result.fold(
      (failure) =>
          emit(current.copyWith(isUploadingPhoto: false, saveFailure: failure)),
      (url) => emit(
        current.copyWith(
          isUploadingPhoto: false,
          profile: current.profile.copyWith(avatarUrl: url),
        ),
      ),
    );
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
    // The phone is optional, but when given it must be a valid number.
    final ValidationError? phoneError = phone.isEmpty
        ? null
        : Validators.validateEgyptPhone(phone);
    if (nameError != null || phoneError != null) {
      emit(current.copyWith(nameError: nameError, phoneError: phoneError));
      return;
    }

    emit(current.copyWith(isSaving: true));
    final result = await _updateProfile(
      fullName: name,
      phone: phone.isEmpty ? '' : Validators.normalizeEgyptPhone(phone)!,
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(current.copyWith(saveFailure: failure)),
      (profile) => emit(current.copyWith(saved: true)),
    );
  }

  void _update(EditProfileReady Function(EditProfileReady state) change) {
    if (state case final EditProfileReady ready) emit(change(ready));
  }
}
