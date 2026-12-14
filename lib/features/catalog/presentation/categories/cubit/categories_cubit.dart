import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/catalog/domain/entities/category_shelf.dart';
import 'package:hetta/features/catalog/domain/usecases/catalog_usecases.dart';

/// ViewModel for the categories tab: the categories, each with its products.
final class CategoriesCubit extends LoadCubit<List<CategoryShelf>> {
  CategoriesCubit(this._getShelves, {required this.languageCode});

  final GetCategoryShelvesUseCase _getShelves;
  final String languageCode;

  @override
  Future<Either<Failure, List<CategoryShelf>>> request() =>
      _getShelves(languageCode: languageCode);
}
