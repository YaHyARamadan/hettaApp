import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_field_group.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/admin/domain/entities/delivery_pricing.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/pricing_offer_chips.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/pricing_preview_card.dart';
import 'package:material_ui/material_ui.dart';

/// Edits the delivery pricing, the delivery offer and the money split, with
/// a live preview of what 3, 5 and 10 km mean. Returns the new pricing.
class DeliveryPricingSheet extends StatefulWidget {
  const DeliveryPricingSheet({super.key, required this.current});

  final DeliveryPricing current;

  static Future<DeliveryPricing?> show(
    BuildContext context,
    DeliveryPricing current,
  ) => showModalBottomSheet<DeliveryPricing>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DeliveryPricingSheet(current: current),
  );

  @override
  State<DeliveryPricingSheet> createState() => _DeliveryPricingSheetState();
}

class _DeliveryPricingSheetState extends State<DeliveryPricingSheet> {
  late final DeliveryPricing _c = widget.current;
  late final TextEditingController _base = TextEditingController(
    text: Formatters.egpField(_c.baseInPiasters),
  );
  late final TextEditingController _perKm = TextEditingController(
    text: Formatters.egpField(_c.perKmInPiasters),
  );
  late final TextEditingController _min = TextEditingController(
    text: Formatters.egpField(_c.minInPiasters),
  );
  late final TextEditingController _max = TextEditingController(
    text: Formatters.egpField(_c.maxInPiasters),
  );
  late final TextEditingController _factor = TextEditingController(
    text: Formatters.plainNumber(_c.roadFactor),
  );
  late final TextEditingController _share = TextEditingController(
    text: '${_c.riderSharePercent}',
  );
  late final TextEditingController _appFee = TextEditingController(
    text: Formatters.plainNumber(_c.appFeePercent),
  );
  late int _adjust = _c.adjustPercent;

  static const TextInputType _decimal = TextInputType.numberWithOptions(
    decimal: true,
  );

  @override
  void dispose() {
    for (final c in [_base, _perKm, _min, _max, _factor, _share, _appFee]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _decimalOf(TextEditingController c) {
    final int? hundredths = Formatters.parseEgp(c.text);
    return hundredths == null ? null : hundredths / 100;
  }

  /// The pricing on screen, or null while a field is not a number.
  DeliveryPricing? get _pricing {
    final List<int?> money = [
      for (final c in [_base, _perKm, _min, _max]) Formatters.parseEgp(c.text),
    ];
    final double? factor = _decimalOf(_factor);
    final double? share = _decimalOf(_share);
    final double? appFee = _decimalOf(_appFee);
    if (money.contains(null) ||
        factor == null ||
        share == null ||
        appFee == null) {
      return null;
    }
    return DeliveryPricing(
      baseInPiasters: money[0]!,
      perKmInPiasters: money[1]!,
      minInPiasters: money[2]!,
      maxInPiasters: money[3]!,
      roadFactor: factor,
      adjustPercent: _adjust,
      riderSharePercent: share.round(),
      appFeePercent: appFee,
    );
  }

  void _save() {
    final DeliveryPricing? pricing = _pricing;
    if (pricing == null || !pricing.isValid) {
      AppSnackBar.error(
        context,
        AppLocalizations.of(context).riderPaymentInvalid,
      );
      return;
    }
    Navigator.of(context).pop(pricing);
  }

  void _changed(String _) => setState(() {});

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
            Text(l10n.adminPricingTitle, style: AppTextStyles.headline),
            const SizedBox(height: 4),
            Text(l10n.adminPricingHint, style: AppTextStyles.caption),
            const SizedBox(height: 12),
            AppFieldGroup(
              keyboardType: _decimal,
              onChanged: _changed,
              fields: [
                (l10n.adminPricingBase, _base),
                (l10n.adminPricingPerKm, _perKm),
                (l10n.adminPricingMin, _min),
                (l10n.adminPricingMax, _max),
                (l10n.adminPricingRoadFactor, _factor),
              ],
            ),
            AppSectionHeader(title: l10n.adminPricingOfferTitle),
            Text(l10n.adminPricingOfferHint, style: AppTextStyles.caption),
            const SizedBox(height: 8),
            PricingOfferChips(
              selected: _adjust,
              onSelected: (value) => setState(() => _adjust = value),
            ),
            AppSectionHeader(title: l10n.adminPricingSplitTitle),
            AppFieldGroup(
              keyboardType: _decimal,
              onChanged: _changed,
              fields: [
                (l10n.adminPricingRiderShare, _share),
                (l10n.adminPricingAppFee, _appFee),
              ],
            ),
            const SizedBox(height: 8),
            PricingPreviewCard(pricing: _pricing),
            const SizedBox(height: 16),
            AppButton(
              label: l10n.adminPricingSave,
              trailingIcon: AppIcons.check,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
