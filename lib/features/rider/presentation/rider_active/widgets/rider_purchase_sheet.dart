import 'dart:typed_data';

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/pickup_photo_preview.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// What a private order cost at the shop: the amount and a photo of the
/// receipt, with the total the customer will pay. Returns both, or null
/// when closed.
class RiderPurchaseSheet extends StatefulWidget {
  const RiderPurchaseSheet({super.key, required this.order});

  final StaffOrder order;

  static Future<({int amount, Uint8List receipt})?> show(
    BuildContext context,
    StaffOrder order,
  ) => showModalBottomSheet<({int amount, Uint8List receipt})>(
    context: context,
    isScrollControlled: true,
    builder: (_) => RiderPurchaseSheet(order: order),
  );

  @override
  State<RiderPurchaseSheet> createState() => _RiderPurchaseSheetState();
}

class _RiderPurchaseSheetState extends State<RiderPurchaseSheet> {
  final TextEditingController _amount = TextEditingController();
  Uint8List? _receipt;

  int? get _piasters {
    final int? value = Formatters.parseEgp(_amount.text);
    if (value == null ||
        value < SetPurchaseUseCase.minAmount ||
        value > SetPurchaseUseCase.maxAmount) {
      return null;
    }
    return value;
  }

  Future<void> _pick(ImageSource source) async {
    final XFile? shot = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (shot == null) return;
    final Uint8List bytes = await shot.readAsBytes();
    if (mounted) setState(() => _receipt = bytes);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final int? amount = _piasters;
    final Uint8List? receipt = _receipt;
    final StaffOrder order = widget.order;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.riderPurchaseTitle, style: AppTextStyles.headline),
            const SizedBox(height: 6),
            Text(
              l10n.riderPurchaseHint,
              style: AppTextStyles.body.copyWith(color: AppColors.ink500),
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: l10n.riderPurchaseAmount,
              hint: l10n.riderPurchaseAmountHint,
              controller: _amount,
              prefixIcon: AppIcons.cash,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            PickupPhotoPreview(
              photo: receipt,
              onTap: () => _pick(ImageSource.camera),
            ),
            TextButton.icon(
              onPressed: () => _pick(ImageSource.gallery),
              icon: const Icon(AppIcons.image),
              label: Text(l10n.riderPurchaseGallery),
            ),
            if (amount != null)
              Text(
                l10n.riderPurchaseNewTotal(
                  Formatters.formatPiasters(
                    order.totalInPiasters - order.subtotalInPiasters + amount,
                    lang,
                  ),
                ),
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
              ),
            const SizedBox(height: 12),
            AppButton(
              label: l10n.riderPurchaseSend,
              trailingIcon: AppIcons.check,
              onPressed: amount == null || receipt == null
                  ? null
                  : () =>
                        Navigator.of(context)
                            .pop((amount: amount, receipt: receipt)),
            ),
          ],
        ),
      ),
    );
  }
}
