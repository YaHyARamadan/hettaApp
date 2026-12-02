import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/offers/domain/entities/offer.dart';
import 'package:hetta/features/offers/domain/usecases/get_offers_usecase.dart';

/// ViewModel for the offers page.
final class OffersCubit extends LoadCubit<List<Offer>> {
  OffersCubit(this._getOffers, {required this.languageCode});

  final GetOffersUseCase _getOffers;
  final String languageCode;

  @override
  Future<Either<Failure, List<Offer>>> request() =>
      _getOffers(languageCode: languageCode);
}
