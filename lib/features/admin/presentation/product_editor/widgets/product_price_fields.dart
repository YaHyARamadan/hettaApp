import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// The price and the optional old (crossed-out) price, in pounds.
class ProductPriceFields extends StatelessWidget {
  const ProductPriceFields({
    super.key,
    required this.price,
    required this.oldPrice,
  });

  final TextEditingController price;
  final TextEditingController oldPrice;

  static const TextInputType _money = TextInputType.numberWithOptions(
    decimal: true,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        AppTextField(
          label: l10n.adminPrice,
          hint: '0.00',
          controller: price,
          keyboardType: _money,
        ),
        AppTextField(
          label: l10n.adminOldPrice,
          hint: '',
          controller: oldPrice,
          keyboardType: _money,
        ),
      ],
    );
  }
}
