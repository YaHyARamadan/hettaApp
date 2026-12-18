import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/couriers/data/couriers_service.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/cubit/courier_apply_state.dart';
import 'package:hetta/features/profile/data/profile_service.dart';
import 'package:hetta/features/profile/domain/entities/user_profile.dart';

class CourierApplyCubit extends Cubit<CourierApplyState> {
  CourierApplyCubit() : super(const CourierApplyState());

  final CouriersService _service = CouriersService();
  final ProfileService _profile = ProfileService();

  Future<void> start() async {
    emit(state.copyWith(isLoading: true, loadFailure: () => null));
    try {
      final UserProfile profile = await _profile.getProfile();
      if (!isClosed) {
        emit(
          state.copyWith(knownName: profile.fullName, knownPhone: profile.phone),
        );
      }
    } catch (_) {}

    try {
      final CourierApplication? application = await _service.mine();
      if (isClosed) return;
      emit(
        state.copyWith(isLoading: false, application: () => application),
      );
    } catch (error) {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, loadFailure: () => toFailure(error)));
    }
  }

  Future<void> becomeRider() => AppServices.auth.refreshAccount();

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
    try {
      final String path = await _service.uploadPaper(
        bytes,
        extension: extension,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          uploading: () => null,
          papers: {...state.papers, paper: path},
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(state.copyWith(uploading: () => null, failure: () => toFailure(error)));
    }
  }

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
    try {
      await _service.submit(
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
    } catch (error) {
      if (isClosed) return false;
      emit(state.copyWith(isSending: false, failure: () => toFailure(error)));
      return false;
    }
  }
}
