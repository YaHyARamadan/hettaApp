import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/requests/presentation/open_requests/cubit/open_requests_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's price: what the items will cost and the delivery fee.
class MakeOfferSheet extends StatefulWidget {
  const MakeOfferSheet({
    super.key,
    required this.cubit,
    required this.requestId,
  });

  final OpenRequestsCubit cubit;
  final String requestId;

  static Future<void> show(
    BuildContext context, {
    required OpenRequestsCubit cubit,
    required String requestId,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => MakeOfferSheet(cubit: cubit, requestId: requestId),
  );

  @override
  State<MakeOfferSheet> createState() => _MakeOfferSheetState();
}

int _piasters(String text) {
  final double? egp = double.tryParse(text.trim().replaceAll(',', '.'));
  return egp == null ? -1 : (egp * 100).round();
}

class _MakeOfferSheetState extends State<MakeOfferSheet> {
  final TextEditingController _items = TextEditingController();
  final TextEditingController _delivery = TextEditingController();
  final TextEditingController _note = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _items.dispose();
    _delivery.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _sending = true);
    final Failure? failure = await widget.cubit.offer(
      requestId: widget.requestId,
      itemsInPiasters: _items.text.trim().isEmpty ? 0 : _piasters(_items.text),
      deliveryInPiasters: _piasters(_delivery.text),
      note: _note.text,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (failure == null) {
      Navigator.of(context).pop();
      AppSnackBar.success(context, l10n.requestOfferSent);
    } else {
      AppSnackBar.error(
        context,
        failure is ValidationFailure
            ? l10n.requestOfferInvalid
            : failureMessage(l10n, failure),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.requestMakeOffer, style: AppTextStyles.title),
          AppTextField(
            label: l10n.requestItemsPrice,
            hint: '0',
            controller: _items,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          AppTextField(
            label: l10n.requestDeliveryPrice,
            hint: '0',
            controller: _delivery,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          AppTextField(label: l10n.requestNote, hint: '', controller: _note),
          const SizedBox(height: 12),
          AppButton(
            label: l10n.requestSendOffer,
            isLoading: _sending,
            onPressed: _send,
          ),
        ],
      ),
    );
  }
}
