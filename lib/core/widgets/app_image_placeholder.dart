import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:material_ui/material_ui.dart';

class AppImagePlaceholder extends StatelessWidget {
  const AppImagePlaceholder({super.key, this.width, this.height});

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    color: AppColors.primarySoft.withValues(alpha: 0.35),
    alignment: Alignment.center,
    child: Icon(AppIcons.image, color: AppColors.primaryDeep),
  );
}
