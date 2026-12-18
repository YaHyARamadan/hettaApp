import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/reports/data/reports_service.dart';
import 'package:hetta/features/reports/domain/entities/report_photo.dart';
import 'package:hetta/features/reports/presentation/order_problem/cubit/order_problem_state.dart';

/// ViewModel for reporting a problem with an order.
final class OrderProblemCubit extends Cubit<OrderProblemState> {
  OrderProblemCubit() : super(const OrderProblemState());

  final ReportsService _service = ReportsService();

  void attach(ReportPhoto photo) {
    if (state.isSending) return;
    emit(OrderProblemState(photo: photo));
  }

  void removePhoto() {
    if (state.isSending) return;
    emit(const OrderProblemState());
  }

  Future<void> send({required String orderId, required String body}) async {
    if (state.isSending || state.reportId != null) return;
    final ReportPhoto? photo = state.photo;
    emit(OrderProblemState(photo: photo, isSending: true));
    try {
      final String id = await _service.openOrderProblem(
        orderId: orderId,
        body: body,
        photo: photo,
      );
      if (isClosed) return;
      emit(OrderProblemState(photo: photo, reportId: id));
    } catch (error) {
      if (isClosed) return;
      emit(OrderProblemState(photo: photo, failure: toFailure(error)));
    }
  }
}
