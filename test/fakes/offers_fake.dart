import 'package:hetta/shared/data/models/offer_model.dart';
import 'package:hetta/features/offers/data/datasources/offers_remote_datasource.dart';

/// Dev-only offers, matching the Supabase seed.
final class OffersMockDataSource implements OffersRemoteDataSource {
  const OffersMockDataSource({this.delay = const Duration(milliseconds: 300)});

  final Duration delay;

  @override
  Future<List<OfferModel>> getOffers({required String languageCode}) async {
    await Future<void>.delayed(delay);
    final bool ar = languageCode.toLowerCase().startsWith('ar');
    return [
      OfferModel(
        id: 'half-off',
        title: ar ? 'خصم لحد 50%' : 'Up to 50% OFF',
        subtitle: ar ? 'اطلب دلوقتي' : 'Shop now',
        imageUrl: '',
      ),
      OfferModel(
        id: 'bogo',
        title: ar ? 'اشتري 1 وخد 1 ببلاش' : 'Buy 1 Get 1 Free',
        subtitle: ar ? 'اطلب دلوقتي' : 'Order now',
        imageUrl: 'assets/images/home/offer_pizza.png',
      ),
      OfferModel(
        id: 'food',
        title: ar ? 'عرض الأكل' : 'Food Offer',
        subtitle: ar ? 'خصم لحد 30%' : 'Up to 30% OFF',
        imageUrl: '',
      ),
      OfferModel(
        id: 'grocery',
        title: ar ? 'عرض البقالة' : 'Grocery Offer',
        subtitle: ar ? 'خصم لحد 40%' : 'Up to 40% OFF',
        imageUrl: '',
      ),
    ];
  }
}
