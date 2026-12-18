import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:material_ui/material_ui.dart';

/// The place's cover picture (else its logo), with the logo overlapping
/// the bottom edge. Back and share float above it (StoreTopButtons).
class StoreCoverHeader extends StatelessWidget {
  const StoreCoverHeader({super.key, required this.store});

  final PartnerPlace store;

  static const double coverHeight = 168;
  static const double logoSize = 64;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    return SizedBox(
      height: coverHeight + safe.top + logoSize / 2,
      child: Stack(
        children: [
          Positioned.fill(
            bottom: logoSize / 2,
            child: AppNetworkImage(source: store.cardImage),
          ),
          if (store.logoUrl.isNotEmpty)
            PositionedDirectional(
              bottom: 0,
              start: 16,
              child: Container(
                width: logoSize,
                height: logoSize,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.line),
                ),
                child: ClipOval(child: AppNetworkImage(source: store.logoUrl)),
              ),
            ),
        ],
      ),
    );
  }
}
