import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/requests/presentation/new_request/widgets/request_payment_option.dart';
import 'package:hetta/shared/presentation/payment_method_text.dart';
import 'package:material_ui/material_ui.dart';

/// The payment methods the company takes now, one row each, and an
/// optional [note] under them.
class RequestPaymentSelector extends StatelessWidget {
  const RequestPaymentSelector({
    super.key,
    required this.methods,
    required this.selectedId,
    required this.onSelected,
    this.note,
  });

  final List<PaymentMethod> methods;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (final (int i, PaymentMethod method) in methods.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          RequestPaymentOption(
            icon: PaymentMethodText.icon(method.id),
            label: PaymentMethodText.name(l10n, method.id),
            selected: method.id == selectedId,
            onTap: () => onSelected(method.id),
          ),
        ],
        if (note case final String text) ...[
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              text,
              style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
            ),
          ),
        ],
      ],
    );
  }
}
