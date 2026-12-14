import 'dart:typed_data';

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/pickup_photo_preview.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Asks the rider for a photo of the order at the restaurant before it
/// counts as picked up, or ([delivery]) of the order handed over at the
/// door before it counts as delivered. Returns the photo, or null when
/// closed.
class PickupPhotoSheet extends StatefulWidget {
  const PickupPhotoSheet({super.key, this.delivery = false});

  final bool delivery;

  static Future<Uint8List?> show(
    BuildContext context, {
    bool delivery = false,
  }) => showModalBottomSheet<Uint8List>(
    context: context,
    isScrollControlled: true,
    builder: (_) => PickupPhotoSheet(delivery: delivery),
  );

  @override
  State<PickupPhotoSheet> createState() => _PickupPhotoSheetState();
}

class _PickupPhotoSheetState extends State<PickupPhotoSheet> {
  Uint8List? _photo;

  Future<void> _take() async {
    final XFile? shot = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 1280,
      imageQuality: 75,
    );
    if (shot == null) return;
    final Uint8List bytes = await shot.readAsBytes();
    if (mounted) setState(() => _photo = bytes);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Uint8List? photo = _photo;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.delivery ? l10n.deliveryPhotoTitle : l10n.pickupPhotoTitle,
              style: AppTextStyles.headline,
            ),
            const SizedBox(height: 6),
            Text(
              widget.delivery ? l10n.deliveryPhotoHint : l10n.pickupPhotoHint,
              style: AppTextStyles.body.copyWith(color: AppColors.ink500),
            ),
            const SizedBox(height: 16),
            PickupPhotoPreview(photo: photo, onTap: _take),
            const SizedBox(height: 16),
            if (photo == null)
              AppButton(
                label: l10n.pickupPhotoTake,
                trailingIcon: AppIcons.camera,
                onPressed: _take,
              )
            else ...[
              AppButton(
                label: l10n.pickupPhotoConfirm,
                trailingIcon: AppIcons.check,
                onPressed: () => Navigator.of(context).pop(photo),
              ),
              TextButton(onPressed: _take, child: Text(l10n.pickupPhotoRetake)),
            ],
          ],
        ),
      ),
    );
  }
}
