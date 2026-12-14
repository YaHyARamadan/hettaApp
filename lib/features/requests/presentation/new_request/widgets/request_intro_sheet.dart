import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/features/requests/presentation/new_request/widgets/request_intro_step.dart';
import 'package:material_ui/material_ui.dart';

/// How "order anything" works, in four steps. Opens by itself on the first
/// visit and from the screen's info button after that.
class RequestIntroSheet extends StatelessWidget {
  const RequestIntroSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const RequestIntroSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> steps = [
      l10n.requestIntroStep1,
      l10n.requestIntroStep2,
      l10n.requestIntroStep3,
      l10n.requestIntroStep4,
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.requestIntroTitle,
              style: AppTextStyles.title.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            for (final (int i, String step) in steps.indexed)
              RequestIntroStep(number: i + 1, text: step),
            const SizedBox(height: 8),
            AppButton(
              label: l10n.requestIntroOk,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
