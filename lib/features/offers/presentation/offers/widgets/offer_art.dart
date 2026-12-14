import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/shared/domain/entities/offer.dart';
import 'package:material_ui/material_ui.dart';

/// An offer's picture, or a shiny "%" badge when it has none.
class OfferArt extends StatelessWidget {
  const OfferArt({super.key, required this.offer, required this.size});

  final Offer offer;
  final double size;

  @override
  Widget build(BuildContext context) => offer.imageUrl.isEmpty
      ? Container(
          width: size * 0.5,
          height: size * 0.5,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(
            AppIcons.offer,
            size: size * 0.24,
            color: AppColors.onPrimary,
          ),
        )
      : AppNetworkImage(
          source: offer.imageUrl,
          width: size,
          height: size,
          fit: AppNetworkImage.pictureFit(offer.imageUrl),
          borderRadius: BorderRadius.circular(10),
        );
}
