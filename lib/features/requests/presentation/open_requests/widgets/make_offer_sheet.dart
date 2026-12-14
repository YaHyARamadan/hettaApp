import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/presentation/open_requests/cubit/open_requests_cubit.dart';
import 'package:hetta/features/requests/presentation/open_requests/widgets/offer_total_preview.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's price: what the items cost, plus an optional raise on the
/// company's delivery fee. The customer sees every part before accepting.
class MakeOfferSheet extends StatefulWidget {
  const MakeOfferSheet({super.key, required this.cubit, required this.request});

  final OpenRequestsCubit cubit;
  final CustomRequest request;

  static Future<void> show(
    BuildContext context, {
    required OpenRequestsCubit cubit,
    required CustomRequest request,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => MakeOfferSheet(cubit: cubit, request: request),
  );

  @override
  State<MakeOfferSheet> createState() => _MakeOfferSheetState();
}

class _MakeOfferSheetState extends State<MakeOfferSheet> {
  final TextEditingController _items = TextEditingController();
  late final TextEditingController _extra = TextEditingController(
    text: switch (widget.request.myExtraInPiasters) {
      final int extra when extra > 0 => (extra / 100).toStringAsFixed(0),
      _ => '',
    },
  );
  final TextEditingController _note = TextEditingController();
  bool _sending = false;

  static const TextInputType _money = TextInputType.numberWithOptions(
    decimal: true,
  );

  @override
  void dispose() {
    _items.dispose();
    _extra.dispose();
    _note.dispose();
    super.dispose();
  }

  int _piasters(TextEditingController c) =>
      c.text.trim().isEmpty ? 0 : Formatters.parseEgp(c.text) ?? -1;

  Future<void> _send() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _sending = true);
    final Failure? failure = await widget.cubit.offer(
      requestId: widget.request.id,
      itemsInPiasters: _piasters(_items),
      extraInPiasters: _piasters(_extra),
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
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.requestMakeOffer, style: AppTextStyles.headline),
            const SizedBox(height: 4),
            Text(
              widget.request.description,
              style: AppTextStyles.caption,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: l10n.requestItemsPrice,
              hint: '0',
              controller: _items,
              keyboardType: _money,
              onChanged: (_) => setState(() {}),
            ),
            AppTextField(
              label: l10n.requestRaiseLabel,
              hint: '0',
              controller: _extra,
              keyboardType: _money,
              onChanged: (_) => setState(() {}),
            ),
            Text(l10n.requestRaiseHint, style: AppTextStyles.caption),
            const SizedBox(height: 8),
            AppTextField(label: l10n.requestNote, hint: '', controller: _note),
            const SizedBox(height: 12),
            OfferTotalPreview(
              itemsInPiasters: _piasters(_items),
              deliveryInPiasters: widget.request.companyDeliveryInPiasters,
              extraInPiasters: _piasters(_extra),
              distanceKm: widget.request.distanceKm,
            ),
            const SizedBox(height: 16),
            AppButton(
              label: l10n.requestSendOffer,
              isLoading: _sending,
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}
