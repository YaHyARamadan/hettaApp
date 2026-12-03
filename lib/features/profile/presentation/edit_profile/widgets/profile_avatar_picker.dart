import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// The round photo with a camera button to change it.
class ProfileAvatarPicker extends StatelessWidget {
  const ProfileAvatarPicker({
    super.key,
    required this.avatarUrl,
    required this.onChangePhoto,
    this.isUploading = false,
  });

  final String avatarUrl;
  final VoidCallback onChangePhoto;

  /// A new photo is being uploaded.
  final bool isUploading;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryDeep, width: 3),
              ),
              child: ClipOval(
                child: ColoredBox(
                  color: AppColors.primary,
                  child: AppNetworkImage(source: avatarUrl),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: IconButton.filled(
              tooltip: AppLocalizations.of(context).profileChangePhoto,
              onPressed: isUploading ? null : onChangePhoto,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surfaceCream,
                foregroundColor: AppColors.onSurface,
                minimumSize: const Size(48, 48),
              ),
              icon: isUploading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Icon(AppIcons.camera),
            ),
          ),
        ],
      ),
    ),
  );
}
