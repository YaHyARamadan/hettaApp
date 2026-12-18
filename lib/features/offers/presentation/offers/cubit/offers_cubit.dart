import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/offers/data/offers_service.dart';
import 'package:hetta/shared/domain/entities/offer.dart';

/// ViewModel for the offers page.
final class OffersCubit extends LoadCubit<List<Offer>> {
  OffersCubit({required this.languageCode});

  final OffersService _service = OffersService();
  final String languageCode;

  @override
  Future<List<Offer>> request() =>
      _service.getOffers(languageCode: languageCode);
}
