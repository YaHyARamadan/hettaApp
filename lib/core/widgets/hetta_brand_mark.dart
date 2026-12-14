import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:material_ui/material_ui.dart';

/// The HETTA logo with its wordmark underneath, as it sits at the top of
/// every page.
class HettaBrandMark extends StatelessWidget {
  const HettaBrandMark({super.key, this.size = 36});

  /// The logo's height; the wordmark scales with it.
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).appName,
    excludeSemantics: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HettaLogo(height: size, width: size),
        Text(
          'HETTA',
          style: AppTextStyles.wordmark.copyWith(
            fontSize: size * 0.3,
            height: 1.1,
            letterSpacing: size * 0.04,
            color: AppColors.onSurface,
          ),
        ),
      ],
    ),
  );
}
