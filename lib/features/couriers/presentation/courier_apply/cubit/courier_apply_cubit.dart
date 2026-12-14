import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/auth/auth.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/domain/usecases/couriers_usecases.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/cubit/courier_apply_state.dart';
import 'package:hetta/features/profile/domain/usecases/profile_usecases.dart';

/// "Register as a partner": explains the work, takes the form and the
/// papers, then follows the answer. Once approved, [becomeRider] reads the
/// account again, which moves the app to the rider's pages.
class CourierApplyCubit extends Cubit<CourierApplyState> {
  CourierApplyCubit(
    this._mine,
    this._upload,
    this._submit,
    this._profile,
    this._refreshAccount,
  ) : super(const CourierApplyState());

  final GetMyCourierApplicationUseCase _mine;
  final UploadCourierPaperUseCase _upload;
  final SubmitCourierApplicationUseCase _submit;
  final GetProfileUseCase _profile;
  final RefreshAccountUseCase _refreshAccount;

  Future<void> start() async {
    emit(state.copyWith(isLoading: true, loadFailure: () => null));
    final (mine, profile) = await (_mine(), _profile()).wait;
    if (isClosed) return;
    profile.fold((_) {}, (p) {
      emit(state.copyWith(knownName: p.fullName, knownPhone: p.phone));
    });
    mine.fold(
      (failure) =>
          emit(state.copyWith(isLoading: false, loadFailure: () => failure)),
      (application) => emit(
        state.copyWith(isLoading: false, application: () => application),
      ),
    );
  }

  /// Reads the account again after the approval: it is a rider now, and
  /// the router takes it to the rider's pages.
  Future<void> becomeRider() => _refreshAccount();

  /// Opens the form; after a rejection it starts from the last answers.
  void startForm() => emit(
    state.copyWith(
      filling: true,
      vehicle: state.vehicle ?? state.application?.vehicle,
    ),
  );

  void setVehicle(CourierVehicle vehicle) =>
      emit(state.copyWith(vehicle: vehicle));

  void setStudent(bool isStudent) => emit(state.copyWith(isStudent: isStudent));

  Future<void> addPaper(
    CourierPaper paper,
    Uint8List bytes, {
    required String extension,
  }) async {
    if (state.uploading != null || state.isSending) return;
    emit(state.copyWith(uploading: () => paper, failure: () => null));
    final result = await _upload(bytes, extension: extension);
    if (isClosed) return;
    result.fold(
      (failure) =>
          emit(state.copyWith(uploading: () => null, failure: () => failure)),
      (path) => emit(
        state.copyWith(
          uploading: () => null,
          papers: {...state.papers, paper: path},
        ),
      ),
    );
  }

  /// Sends the form. True when it went; the page then shows "under review".
  Future<bool> send({
    required String fullName,
    required String phone,
    required String address,
    required String city,
    required String age,
  }) async {
    if (state.isSending || state.uploading != null) return false;
    emit(state.copyWith(isSending: true, failure: () => null));
    final double? years = Formatters.parseNumber(age);
    final result = await _submit(
      vehicle: state.vehicle,
      fullName: fullName,
      phone: Formatters.latinDigits(phone),
      address: address,
      city: city,
      age: years == null || years != years.roundToDouble()
          ? null
          : years.toInt(),
      isStudent: state.isStudent,
      papers: state.papers,
    );
    if (isClosed) return false;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(state.copyWith(isSending: false, failure: () => failure));
      return false;
    }
    // Read it back: the page now follows the answer.
    emit(
      state.copyWith(
        isLoading: true,
        isSending: false,
        filling: false,
        papers: const {},
      ),
    );
    await start();
    return true;
  }
}
