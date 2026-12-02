import 'package:hetta/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Back on the start side; the favorite toggle sits on the end side.
class ProductTopBar extends StatelessWidget {
  const ProductTopBar({super.key, required this.productId, this.trailing});

  final String productId;

  /// The favorite button, supplied by the favorites feature.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Row(
      children: [
        const BackButton(color: AppColors.onSurface),
        const Spacer(),
        ?trailing,
      ],
    ),
  );
}
