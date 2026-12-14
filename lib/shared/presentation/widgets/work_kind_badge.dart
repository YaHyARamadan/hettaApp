import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/shared/domain/entities/order_kind.dart';
import 'package:material_ui/material_ui.dart';

/// The top of a rider's card, telling the kinds apart at a glance: a
/// restaurant, a market, or mail for a special ("order anything") order.
/// A store's picture, when it has one, carries the same icon in its corner.
class WorkKindBadge extends StatelessWidget {
  const WorkKindBadge({
    super.key,
    required this.kind,
    this.imageUrl = '',
    this.size = 44,
  });

  final OrderKind kind;
  final String imageUrl;
  final double size;

  static IconData iconOf(OrderKind kind) => switch (kind) {
    OrderKind.restaurant => AppIcons.restaurant,
    OrderKind.market => AppIcons.market,
    OrderKind.parcel || OrderKind.other => AppIcons.mail,
  };

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(12);
    if (imageUrl.isNotEmpty) {
      final double mark = size * 0.46;
      return SizedBox(
        width: size + 4,
        height: size + 4,
        child: Stack(
          children: [
            AppNetworkImage(
              source: imageUrl,
              width: size,
              height: size,
              borderRadius: radius,
            ),
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: Container(
                width: mark,
                height: mark,
                decoration: BoxDecoration(
                  color: AppColors.riderTile,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
                child: Icon(
                  iconOf(kind),
                  color: AppColors.onPrimary,
                  size: mark * 0.6,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.riderTile,
        borderRadius: radius,
      ),
      child: Icon(iconOf(kind), color: AppColors.onPrimary, size: size * 0.5),
    );
  }
}
