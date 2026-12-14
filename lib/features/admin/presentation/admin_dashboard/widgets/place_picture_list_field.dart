import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// A titled row of pictures (menu pages or photos): each with a remove
/// button, then a tile that picks one more from the gallery.
class PlacePictureListField extends StatelessWidget {
  const PlacePictureListField({
    super.key,
    required this.title,
    required this.images,
    required this.isUploading,
    required this.canAdd,
    required this.onPicked,
    required this.onRemove,
  });

  final String title;
  final List<String> images;
  final bool isUploading;

  /// False at the limit, or while another picture uploads.
  final bool canAdd;
  final Future<void> Function(XFile picked) onPicked;
  final ValueChanged<int> onRemove;

  static const double _size = 84;

  Future<void> _pick() async {
    final XFile? picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked != null) await onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: _size,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final (int i, String url) in images.indexed)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Stack(
                    children: [
                      AppNetworkImage(
                        source: url,
                        width: _size,
                        height: _size,
                        borderRadius: AppRadii.cardAll,
                      ),
                      PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: IconButton.filledTonal(
                          visualDensity: VisualDensity.compact,
                          tooltip: l10n.placeRemovePicture,
                          onPressed: () => onRemove(i),
                          icon: const Icon(AppIcons.close, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              Semantics(
                button: true,
                label: l10n.placeAddPicture,
                child: InkWell(
                  borderRadius: AppRadii.cardAll,
                  onTap: canAdd ? _pick : null,
                  child: Ink(
                    width: _size,
                    height: _size,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCream,
                      borderRadius: AppRadii.cardAll,
                    ),
                    child: Center(
                      child: isUploading
                          ? const CircularProgressIndicator()
                          : Icon(AppIcons.add, color: AppColors.onSurface),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
