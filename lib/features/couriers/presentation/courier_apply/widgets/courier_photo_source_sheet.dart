import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Take the picture now or pick one already on the phone.
class CourierPhotoSourceSheet extends StatelessWidget {
  const CourierPhotoSourceSheet({super.key});

  static Future<ImageSource?> show(BuildContext context) =>
      showModalBottomSheet<ImageSource>(
        context: context,
        showDragHandle: true,
        builder: (_) => const CourierPhotoSourceSheet(),
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (IconData icon, String label, ImageSource source) in [
            (AppIcons.camera, l10n.courierTakePhoto, ImageSource.camera),
            (AppIcons.photos, l10n.courierFromGallery, ImageSource.gallery),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              onTap: () => Navigator.of(context).pop(source),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
