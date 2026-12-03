import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';
import 'package:hetta/features/merchant/domain/usecases/merchant_usecases.dart';

final class MyStoresCubit extends LoadCubit<List<MyStore>> {
  MyStoresCubit(this._get);

  final GetMyStoresUseCase _get;

  @override
  Future<Either<Failure, List<MyStore>>> request() => _get();
}
