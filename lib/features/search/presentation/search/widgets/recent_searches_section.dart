import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/search/presentation/search/widgets/search_chips_section.dart';
import 'package:material_ui/material_ui.dart';

class RecentSearchesSection extends StatelessWidget {
  const RecentSearchesSection({
    super.key,
    required this.searches,
    required this.onSelect,
    required this.onClear,
  });

  final List<String> searches;
  final ValueChanged<String> onSelect;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SearchChipsSection(
      title: l10n.searchRecent,
      searches: searches,
      icon: AppIcons.history,
      onSelect: onSelect,
      actionLabel: l10n.searchClearAll,
      onAction: onClear,
    );
  }
}
