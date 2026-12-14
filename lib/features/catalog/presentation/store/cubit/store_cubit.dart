import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/catalog/domain/entities/store_page.dart';
import 'package:hetta/features/catalog/domain/usecases/get_store_page_usecase.dart';

/// A restaurant's page: the place, its products and its distance.
final class StoreCubit extends LoadCubit<StorePage> {
  StoreCubit(this._getPage, this.storeId, this.languageCode);

  final GetStorePageUseCase _getPage;
  final String storeId;
  final String languageCode;

  @override
  Future<Either<Failure, StorePage>> request() =>
      _getPage(storeId, languageCode: languageCode);
}
