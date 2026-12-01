import 'package:hetta/core/widgets/app_pill_chip.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:material_ui/material_ui.dart';

/// A titled group of search terms shown as wrapping pill chips. The recent
/// and popular sections are both built on it.
class SearchChipsSection extends StatelessWidget {
  const SearchChipsSection({
    super.key,
    required this.title,
    required this.searches,
    required this.icon,
    required this.onSelect,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final List<String> searches;
  final IconData icon;
  final ValueChanged<String> onSelect;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: title,
          actionLabel: actionLabel,
          onAction: onAction,
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final String term in searches)
              AppPillChip(label: term, icon: icon, onTap: () => onSelect(term)),
          ],
        ),
      ],
    ),
  );
}
