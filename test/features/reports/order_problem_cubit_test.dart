import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/features/reports/domain/entities/report_photo.dart';
import 'package:hetta/features/reports/domain/usecases/reports_usecases.dart';
import 'package:hetta/features/reports/presentation/order_problem/cubit/order_problem_cubit.dart';

import 'reports_usecases_test.dart' show RecordingReportsRepository;

void main() {
  late RecordingReportsRepository repository;
  late OrderProblemCubit cubit;

  setUp(() {
    repository = RecordingReportsRepository();
    cubit = OrderProblemCubit(OpenOrderProblemUseCase(repository));
  });
  tearDown(() => cubit.close());

  test('the photo goes with the report, and the report id comes back', () async {
    cubit.attach(ReportPhoto(bytes: Uint8List(8), extension: 'png'));
    await cubit.send(orderId: '12', body: 'The cola was missing');

    expect(repository.calls, ['problem:12:png']);
    expect(cubit.state.reportId, '7');
    expect(cubit.state.isSending, isFalse);
  });

  test('too little text fails and keeps the photo', () async {
    cubit.attach(ReportPhoto(bytes: Uint8List(8), extension: 'jpg'));
    await cubit.send(orderId: '12', body: 'bad');

    expect(repository.calls, isEmpty);
    expect(cubit.state.failure, isNotNull);
    expect(cubit.state.photo, isNotNull);
  });

  test('a removed photo is not sent', () async {
    cubit
      ..attach(ReportPhoto(bytes: Uint8List(8), extension: 'jpg'))
      ..removePhoto();
    await cubit.send(orderId: '12', body: 'It came very late');

    expect(repository.calls, ['problem:12:-']);
  });
}
