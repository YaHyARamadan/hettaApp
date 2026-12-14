import 'package:flutter_animate/flutter_animate.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_ambient_motion.dart';
import 'package:hetta/core/widgets/app_pressable.dart';
import 'package:hetta/features/offers/presentation/offers/widgets/offer_art.dart';
import 'package:hetta/features/offers/presentation/offers/widgets/offer_order_button.dart';
import 'package:hetta/shared/domain/entities/offer.dart';
import 'package:hetta/shared/presentation/offer_theme_style.dart';
import 'package:material_ui/material_ui.dart';

/// A big full-width offer, the way its owner styled it: the picture on the
/// end side gently floating, the title large, and "Order now".
class OfferBanner extends StatelessWidget {
  const OfferBanner({super.key, required this.offer, required this.onOrder});

  final Offer offer;
  final VoidCallback onOrder;

  @override
  Widget build(BuildContext context) {
    final OfferThemeStyle style = OfferThemeStyle.of(offer.theme);
    final bool still = MediaQuery.disableAnimationsOf(context);
    Widget art = OfferArt(offer: offer, size: 150);
    // The endless float stays off where nothing may run forever (tests).
    if (!still && AppAmbientMotion.enabled) {
      art = art
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          .moveY(begin: -4, end: 4, duration: 2200.ms, curve: Curves.easeInOut);
    }
    return AppPressable(
      builder: (context, hovered, child) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 184,
        decoration: BoxDecoration(
          gradient: style.gradient,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDeep.withValues(
                alpha: hovered ? 0.5 : 0.3,
              ),
              blurRadius: hovered ? 32 : 24,
              offset: Offset(0, hovered ? 14 : 8),
            ),
          ],
        ),
        child: child,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onOrder,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 8, 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        offer.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.headline.copyWith(
                          color: style.foreground,
                          height: 1.1,
                        ),
                      ),
                      if (offer.subtitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          offer.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body.copyWith(
                            color: style.foreground.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      OfferOrderButton(theme: offer.theme, onPressed: onOrder),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                art,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
