import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/utils/validators.dart';
import 'package:hetta/features/profile/domain/entities/user_profile.dart';

sealed class EditProfileState extends Equatable {
  const EditProfileState();

  @override
  List<Object?> get props => [];
}

final class EditProfileLoading extends EditProfileState {
  const EditProfileLoading();
}

final class EditProfileError extends EditProfileState {
  const EditProfileError(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// The form: what the user typed, what is wrong with it, and how saving went.
final class EditProfileReady extends EditProfileState {
  const EditProfileReady({
    required this.profile,
    required this.fullName,
    required this.phone,
    this.nameError,
    this.phoneError,
    this.isSaving = false,
    this.saved = false,
    this.saveFailure,
    this.isUploadingPhoto = false,
  });

  /// The saved profile, for the fields the user can't change (email).
  final UserProfile profile;
  final String fullName;
  final String phone;
  final ValidationError? nameError;
  final ValidationError? phoneError;
  final bool isSaving;
  final bool saved;
  final Failure? saveFailure;
  final bool isUploadingPhoto;

  EditProfileReady copyWith({
    UserProfile? profile,
    bool? isUploadingPhoto,
    String? fullName,
    String? phone,
    ValidationError? nameError,
    ValidationError? phoneError,
    bool? isSaving,
    bool? saved,
    Failure? saveFailure,
  }) => EditProfileReady(
    profile: profile ?? this.profile,
    isUploadingPhoto: isUploadingPhoto ?? this.isUploadingPhoto,
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    nameError: nameError,
    phoneError: phoneError,
    isSaving: isSaving ?? this.isSaving,
    saved: saved ?? this.saved,
    saveFailure: saveFailure,
  );

  @override
  List<Object?> get props => [
    profile,
    fullName,
    phone,
    nameError,
    phoneError,
    isSaving,
    saved,
    saveFailure,
    isUploadingPhoto,
  ];
}
