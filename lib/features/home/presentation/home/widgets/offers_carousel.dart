import 'package:hetta/features/home/presentation/home/widgets/home_offer_card.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/features/offers/domain/entities/offer.dart';
import 'package:material_ui/material_ui.dart';

class OffersCarousel extends StatefulWidget {
  const OffersCarousel({super.key, required this.offers});

  final List<Offer> offers;

  @override
  State<OffersCarousel> createState() => _OffersCarouselState();
}

class _OffersCarouselState extends State<OffersCarousel> {
  late final PageController _controller = PageController(
    viewportFraction: 0.92,
  );
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 14),
        SizedBox(
          height: 140,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.offers.length,
            onPageChanged: (int page) => setState(() => _page = page),
            itemBuilder: (BuildContext context, int index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: HomeOfferCard(offer: widget.offers[index]),
            ),
          ),
        ),
        if (widget.offers.length > 1) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int index = 0; index < widget.offers.length; index++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: index == _page ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: index == _page
                        ? AppColors.onPrimary
                        : AppColors.primaryDeep,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 6),
      ],
    );
  }
}
