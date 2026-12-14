import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/reports/domain/entities/report_photo.dart';
import 'package:hetta/features/reports/domain/usecases/reports_usecases.dart';
import 'package:hetta/features/reports/presentation/order_problem/cubit/order_problem_state.dart';

/// ViewModel for reporting a problem with an order: the screenshot, and
/// sending it all to customer service.
final class OrderProblemCubit extends Cubit<OrderProblemState> {
  OrderProblemCubit(this._open) : super(const OrderProblemState());

  final OpenOrderProblemUseCase _open;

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
    final result = await _open(orderId: orderId, body: body, photo: photo);
    if (isClosed) return;
    result.fold(
      (failure) => emit(OrderProblemState(photo: photo, failure: failure)),
      (id) => emit(OrderProblemState(photo: photo, reportId: id)),
    );
  }
}
