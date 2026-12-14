import 'package:hetta/core/widgets/app_tab_strip.dart';
import 'package:material_ui/material_ui.dart';

/// The store's parts (products, menu, photos, what it offers) behind one
/// strip of tabs: one part at a time instead of a long page.
class StoreSectionTabs extends StatelessWidget {
  const StoreSectionTabs({super.key, required this.sections});

  /// Each part's tab label and what it shows.
  final List<(String, Widget)> sections;

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty) return const SizedBox.shrink();
    return DefaultTabController(
      length: sections.length,
      child: Builder(
        builder: (context) {
          final TabController tabs = DefaultTabController.of(context);
          return AnimatedBuilder(
            animation: tabs,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTabStrip(
                  tabs: [for (final (label, _) in sections) Text(label)],
                ),
                const SizedBox(height: 4),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Padding(
                    key: ValueKey<int>(tabs.index),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: sections[tabs.index].$2,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
