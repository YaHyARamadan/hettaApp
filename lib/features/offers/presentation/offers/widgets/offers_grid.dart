import 'package:hetta/features/offers/domain/entities/offer.dart';
import 'package:hetta/features/offers/presentation/offers/widgets/offer_tile.dart';
import 'package:material_ui/material_ui.dart';

class OffersGrid extends StatelessWidget {
  const OffersGrid({super.key, required this.offers, required this.onOrder});

  final List<Offer> offers;
  final ValueChanged<Offer> onOrder;

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: offers.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 0.78,
    ),
    itemBuilder: (BuildContext context, int index) =>
        OfferTile(offer: offers[index], onOrder: () => onOrder(offers[index])),
  );
}
