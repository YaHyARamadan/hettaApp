import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/presentation/shared/request_kind_text.dart';
import 'package:hetta/features/requests/presentation/shared/request_tag.dart';
import 'package:hetta/shared/presentation/payment_method_text.dart';
import 'package:material_ui/material_ui.dart';

/// The kind of a request and how the customer pays, side by side. Older
/// requests had no kind; they show the payment only.
class RequestTags extends StatelessWidget {
  const RequestTags({super.key, required this.request});

  final CustomRequest request;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        if (request.kind != RequestKind.other)
          RequestTag(
            icon: RequestKindText.icon(request.kind),
            label: RequestKindText.label(l10n, request.kind),
          ),
        RequestTag(
          icon: PaymentMethodText.icon(request.paymentMethodId),
          label: l10n.requestPaysWith(
            PaymentMethodText.name(l10n, request.paymentMethodId),
          ),
        ),
      ],
    );
  }
}
