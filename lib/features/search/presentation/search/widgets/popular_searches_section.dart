import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/search/presentation/search/widgets/search_chips_section.dart';
import 'package:material_ui/material_ui.dart';

class PopularSearchesSection extends StatelessWidget {
  const PopularSearchesSection({
    super.key,
    required this.searches,
    required this.onSelect,
  });

  final List<String> searches;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => SearchChipsSection(
    title: AppLocalizations.of(context).searchPopular,
    searches: searches,
    icon: AppIcons.trending,
    onSelect: onSelect,
  );
}
