import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/presentation/shared/request_kind_text.dart';
import 'package:material_ui/material_ui.dart';

/// What the customer wants, in their own words. The example in the field
/// follows the chosen [kind].
class RequestDescriptionField extends StatelessWidget {
  const RequestDescriptionField({
    super.key,
    required this.controller,
    required this.kind,
  });

  final TextEditingController controller;
  final RequestKind? kind;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    minLines: 3,
    maxLines: 6,
    maxLength: 1000,
    decoration: InputDecoration(
      // The limit stays, without a counter under the field.
      counterText: '',
      hintText: RequestKindText.hint(AppLocalizations.of(context), kind),
    ),
  );
}
