import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// The first product's picture on a soft tile, or a receipt without one.
class OrderCardThumb extends StatelessWidget {
  const OrderCardThumb({super.key, required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppColors.surfaceCream,
      borderRadius: BorderRadius.circular(10),
    ),
    child: imageUrl.isEmpty
        ? Icon(AppIcons.receipt, size: 22, color: AppColors.ink700)
        : AppNetworkImage(
            source: imageUrl,
            fit: AppNetworkImage.pictureFit(imageUrl),
            borderRadius: BorderRadius.circular(8),
          ),
  );
}
