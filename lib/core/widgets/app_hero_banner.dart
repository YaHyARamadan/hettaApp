import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// A short intro under a page's header: the title and one line under it.
/// Compact on purpose: the page's content starts right after it.
class AppHeroBanner extends StatelessWidget {
  const AppHeroBanner({
    super.key,
    required this.title,
    required this.subtitle,
    this.imageAsset,
  });

  final String title;
  final String subtitle;

  /// Kept for callers; pages no longer carry a mascot here.
  final String? imageAsset;

  @override
  Widget build(BuildContext context) => Padding(
    // The page's header already names it: only the line under it shows,
    // and [title] stays for screen readers.
    padding: const EdgeInsets.only(top: 2, bottom: 8),
    child: Semantics(
      label: title,
      child: Text(
        subtitle,
        style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
      ),
    ),
  );
}
