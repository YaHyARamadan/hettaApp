import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/presentation/new_request/widgets/request_kind_pill.dart';
import 'package:hetta/features/requests/presentation/shared/request_kind_text.dart';
import 'package:material_ui/material_ui.dart';

/// Restaurant, market or parcel, side by side.
class RequestKindSelector extends StatelessWidget {
  const RequestKindSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final RequestKind? selected;
  final ValueChanged<RequestKind> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: [
        for (final (int i, RequestKind kind)
            in RequestKind.choices.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: RequestKindPill(
              icon: RequestKindText.icon(kind),
              label: RequestKindText.label(l10n, kind),
              selected: kind == selected,
              onTap: () => onSelected(kind),
            ),
          ),
        ],
      ],
    );
  }
}
