import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/catalog/domain/entities/category.dart';
import 'package:hetta/features/catalog/domain/usecases/catalog_usecases.dart';

/// ViewModel for the categories tab.
final class CategoriesCubit extends LoadCubit<List<Category>> {
  CategoriesCubit(this._getCategories, {required this.languageCode});

  final GetCategoriesUseCase _getCategories;
  final String languageCode;

  @override
  Future<Either<Failure, List<Category>>> request() =>
      _getCategories(languageCode: languageCode);
}
