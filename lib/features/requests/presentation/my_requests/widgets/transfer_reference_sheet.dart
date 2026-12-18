import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/payment/presentation/payment/widgets/payment_transfer_card.dart';
import 'package:hetta/features/requests/data/requests_service.dart';
import 'package:material_ui/material_ui.dart';

/// Before accepting a price on a request paid by InstaPay or Vodafone Cash:
/// the total to send, where to send it and the field for the transfer's
/// reference. Closes with the reference, or null when dismissed.
class TransferReferenceSheet extends StatefulWidget {
  const TransferReferenceSheet({
    super.key,
    required this.method,
    required this.totalInPiasters,
  });

  final PaymentMethod method;
  final int totalInPiasters;

  static Future<String?> show(
    BuildContext context, {
    required PaymentMethod method,
    required int totalInPiasters,
  }) => showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => TransferReferenceSheet(
      method: method,
      totalInPiasters: totalInPiasters,
    ),
  );

  @override
  State<TransferReferenceSheet> createState() => _TransferReferenceSheetState();
}

class _TransferReferenceSheetState extends State<TransferReferenceSheet> {
  String _reference = '';

  bool get _ready =>
      _reference.trim().length >= RequestsService.minReference;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return Padding(
      // Keeps the field above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.requestTransferTitle(
                  Formatters.formatPiasters(widget.totalInPiasters, lang),
                ),
                style: AppTextStyles.title.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.requestTransferBody,
                style: AppTextStyles.body.copyWith(color: AppColors.ink700),
              ),
              const SizedBox(height: 12),
              PaymentTransferCard(
                method: widget.method,
                reference: _reference,
                onReferenceChanged: (value) =>
                    setState(() => _reference = value),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: l10n.requestTransferConfirm,
                onPressed: _ready
                    ? () => Navigator.of(context).pop(_reference.trim())
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
