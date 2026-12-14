import 'dart:async';

import 'package:hetta/core/theme/app_motion.dart';
import 'package:hetta/features/home/presentation/home/widgets/carousel_dots.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_offer_card.dart';
import 'package:hetta/shared/domain/entities/offer.dart';
import 'package:material_ui/material_ui.dart';

/// The offers, one card at a time with the next one peeking in. It moves
/// on by itself every few seconds and waits while the user drags it.
class OffersCarousel extends StatefulWidget {
  const OffersCarousel({super.key, required this.offers});

  final List<Offer> offers;

  /// Off in widget tests so `pumpAndSettle` can settle.
  static bool autoPlay = true;

  @override
  State<OffersCarousel> createState() => _OffersCarouselState();
}

class _OffersCarouselState extends State<OffersCarousel> {
  static const Duration _every = Duration(seconds: 5);

  late final PageController _controller = PageController(viewportFraction: 0.9);
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    _timer?.cancel();
    if (!OffersCarousel.autoPlay || widget.offers.length < 2) return;
    _timer = Timer.periodic(_every, (_) {
      if (!_controller.hasClients) return;
      _controller.animateToPage(
        (_page + 1) % widget.offers.length,
        duration: AppMotion.long,
        curve: AppMotion.emphasized,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 144,
        child: NotificationListener<ScrollStartNotification>(
          onNotification: (notification) {
            if (notification.dragDetails != null) _restart();
            return false;
          },
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.offers.length,
            onPageChanged: (int page) => setState(() => _page = page),
            itemBuilder: (BuildContext context, int index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: HomeOfferCard(offer: widget.offers[index]),
            ),
          ),
        ),
      ),
      if (widget.offers.length > 1) ...[
        const SizedBox(height: 10),
        CarouselDots(count: widget.offers.length, current: _page),
      ],
      const SizedBox(height: 8),
    ],
  );
}
