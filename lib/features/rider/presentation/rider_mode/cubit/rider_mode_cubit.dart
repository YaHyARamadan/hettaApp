import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/rider/data/rider_service.dart';

/// ViewModel for switching a rider between delivering and shopping.
final class RiderModeCubit extends Cubit<bool> {
  RiderModeCubit() : super(false);

  final RiderService _service = RiderService();

  bool get isShopping => AppServices.session.isShopping;

  Future<Failure?> shop() async {
    if (state) return null;
    emit(true);
    try {
      await _service.setOnline(false);
      if (isClosed) return null;
      emit(false);
      AppServices.session.setShopping(true);
      return null;
    } catch (error) {
      if (isClosed) return null;
      emit(false);
      return toFailure(error);
    }
  }

  void ride() => AppServices.session.setShopping(false);
}
