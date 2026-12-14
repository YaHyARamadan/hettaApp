import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/widgets/courier_hint_row.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/widgets/courier_rejected_note.dart';
import 'package:material_ui/material_ui.dart';

/// How delivering with Hetta works and what to have ready. After a
/// rejection, why it was turned down comes first.
class CourierIntro extends StatelessWidget {
  const CourierIntro({super.key, this.rejectedFor});

  /// The reason of the last rejection; null when there was none.
  final String? rejectedFor;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? reason = rejectedFor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (reason != null) ...[
          CourierRejectedNote(reason: reason),
          const SizedBox(height: 24),
        ],
        const AppIconCircle(icon: AppIcons.delivery, size: 72, iconSize: 40),
        const SizedBox(height: 16),
        Text(
          l10n.courierIntroTitle,
          style: AppTextStyles.headline.copyWith(color: AppColors.onSurface),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.courierIntroBody,
          style: AppTextStyles.body.copyWith(color: AppColors.ink700),
        ),
        const SizedBox(height: 16),
        for (final (IconData icon, String title, String body) in [
          (AppIcons.timer, l10n.courierHintTime, l10n.courierHintTimeBody),
          (AppIcons.bicycle, l10n.courierHintWays, l10n.courierHintWaysBody),
          (AppIcons.wallet, l10n.courierHintEarn, l10n.courierHintEarnBody),
          (AppIcons.idCard, l10n.courierHintPapers, l10n.courierHintPapersBody),
        ])
          CourierHintRow(icon: icon, title: title, body: body),
      ],
    );
  }
}
