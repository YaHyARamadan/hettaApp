import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// A bottom sheet with a field for the promo code.
class PromoCodeSheet extends StatefulWidget {
  const PromoCodeSheet({super.key, required this.onApply});

  final ValueChanged<String> onApply;

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<String> onApply,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceCream,
    showDragHandle: true,
    builder: (_) => PromoCodeSheet(onApply: onApply),
  );

  @override
  State<PromoCodeSheet> createState() => _PromoCodeSheetState();
}

class _PromoCodeSheetState extends State<PromoCodeSheet> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    widget.onApply(_controller.text);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.cartPromoTitle,
            style: AppTextStyles.title.copyWith(color: AppColors.onSurface),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _apply(),
            decoration: const InputDecoration(hintText: 'HETTA10'),
          ),
          const SizedBox(height: 16),
          AppButton(label: l10n.cartPromoApply, onPressed: _apply),
        ],
      ),
    );
  }
}
