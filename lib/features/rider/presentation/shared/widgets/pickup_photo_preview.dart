import 'dart:typed_data';

import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_motion.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:material_ui/material_ui.dart';

/// The photo just taken, or a dashed camera frame inviting one.
class PickupPhotoPreview extends StatelessWidget {
  const PickupPhotoPreview({
    super.key,
    required this.photo,
    required this.onTap,
  });

  final Uint8List? photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 4 / 3,
    child: Material(
      color: AppColors.surfaceCream,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.cardAll,
        side: BorderSide(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: AnimatedSwitcher(
          duration: AppMotion.medium,
          child: photo == null
              ? Center(
                  child: Icon(
                    AppIcons.camera,
                    size: 48,
                    color: AppColors.ink300,
                  ),
                )
              : Image.memory(
                  photo!,
                  key: ValueKey(photo.hashCode),
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
        ),
      ),
    ),
  );
}
