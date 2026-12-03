import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/features/places/domain/usecases/places_usecases.dart';

/// ViewModel for a list of partner places (one category, or all for admins),
/// with save and delete for the admin.
final class PlacesCubit extends LoadCubit<List<PartnerPlace>> {
  PlacesCubit(this._get, this._save, this._delete, {this.categoryId});

  final GetPlacesUseCase _get;
  final SavePlaceUseCase _save;
  final DeletePlaceUseCase _delete;
  final String? categoryId;

  @override
  Future<Either<Failure, List<PartnerPlace>>> request() =>
      _get(categoryId: categoryId);

  Future<Failure?> save(PartnerPlace place) async {
    final result = await _save(place);
    if (isClosed) return null;
    if (result.isRight()) await load(silent: true);
    return result.getLeft().toNullable();
  }

  Future<Failure?> delete(String placeId) async {
    final result = await _delete(placeId);
    if (isClosed) return null;
    await load(silent: true);
    return result.getLeft().toNullable();
  }
}
