import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/widgets/courier_photo_source_sheet.dart';
import 'package:hetta/features/couriers/presentation/shared/courier_text.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// One paper to photograph. Tapping it takes or picks a picture (sized
/// down to stay sharp and light) and hands it to [onPicked]; once added,
/// tapping again replaces it.
class CourierPaperField extends StatelessWidget {
  const CourierPaperField({
    super.key,
    required this.paper,
    required this.added,
    required this.isUploading,
    required this.enabled,
    required this.onPicked,
  });

  final CourierPaper paper;
  final bool added;
  final bool isUploading;
  final bool enabled;
  final ValueChanged<XFile> onPicked;

  Future<void> _pick(BuildContext context) async {
    final ImageSource? source = await CourierPhotoSourceSheet.show(context);
    if (source == null) return;
    final XFile? picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color done = AppColors.readableOn(
      AppColors.surface,
      AppColors.success,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        child: AppSurfaceCard(
          onTap: enabled && !isUploading ? () => _pick(context) : null,
          child: Row(
            children: [
              AppIconCircle(
                icon: CourierText.paperIcon(paper),
                size: 40,
                iconSize: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      CourierText.paper(l10n, paper),
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    Text(
                      added ? l10n.courierPhotoAdded : l10n.courierAddPhoto,
                      style: AppTextStyles.caption.copyWith(
                        color: added ? done : AppColors.ink500,
                      ),
                    ),
                  ],
                ),
              ),
              if (isUploading)
                const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              else
                Icon(
                  added ? AppIcons.successCheck : AppIcons.camera,
                  color: added ? done : AppColors.ink500,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
