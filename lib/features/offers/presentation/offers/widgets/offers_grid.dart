import 'package:hetta/core/widgets/app_stagger_in.dart';
import 'package:hetta/features/offers/presentation/offers/widgets/offer_banner.dart';
import 'package:hetta/features/offers/presentation/offers/widgets/offer_tile.dart';
import 'package:hetta/shared/domain/entities/offer.dart';
import 'package:material_ui/material_ui.dart';

/// The big banners first, then the rest two by two, arriving one after
/// another.
class OffersGrid extends StatelessWidget {
  const OffersGrid({super.key, required this.offers, required this.onOrder});

  final List<Offer> offers;
  final ValueChanged<Offer> onOrder;

  @override
  Widget build(BuildContext context) {
    final List<Offer> banners = [
      for (final Offer offer in offers)
        if (offer.featured) offer,
    ];
    final List<Offer> tiles = [
      for (final Offer offer in offers)
        if (!offer.featured) offer,
    ];
    return Column(
      children: [
        for (final (int index, Offer offer) in banners.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppStaggerIn(
              index: index,
              child: OfferBanner(offer: offer, onOrder: () => onOrder(offer)),
            ),
          ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: tiles.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (BuildContext context, int index) => AppStaggerIn(
            index: banners.length + index,
            child: OfferTile(
              offer: tiles[index],
              onOrder: () => onOrder(tiles[index]),
            ),
          ),
        ),
      ],
    );
  }
}
