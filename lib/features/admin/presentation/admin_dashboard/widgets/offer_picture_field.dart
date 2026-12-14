import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// The offer picture; tapping it picks one from the gallery and hands its
/// bytes to [onPicked], which uploads it.
class OfferPictureField extends StatelessWidget {
  const OfferPictureField({
    super.key,
    required this.imageUrl,
    required this.isUploading,
    required this.onPicked,
  });

  final String imageUrl;
  final bool isUploading;
  final Future<void> Function(XFile picked) onPicked;

  Future<void> _pick() async {
    final XFile? picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked != null) await onPicked(picked);
  }

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: isUploading ? null : _pick,
    child: Ink(
      height: 140,
      decoration: BoxDecoration(
        color: AppColors.surfaceCream,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (imageUrl.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: AppNetworkImage(source: imageUrl, fit: BoxFit.contain),
            )
          else
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(AppIcons.camera, size: 36),
                Text(AppLocalizations.of(context).adminChoosePicture),
              ],
            ),
          if (isUploading) const CircularProgressIndicator(),
        ],
      ),
    ),
  );
}
