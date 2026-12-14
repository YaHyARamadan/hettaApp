import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/reports/domain/entities/report_photo.dart';
import 'package:hetta/features/reports/presentation/order_problem/widgets/problem_order_card.dart';
import 'package:hetta/features/reports/presentation/order_problem/widgets/problem_section_card.dart';
import 'package:hetta/features/reports/presentation/order_problem/widgets/problem_story_field.dart';
import 'package:hetta/features/reports/presentation/order_problem/widgets/report_photo_field.dart';
import 'package:material_ui/material_ui.dart';

/// The fixed order, the customer's words, a photo, and who will see it.
class OrderProblemForm extends StatelessWidget {
  const OrderProblemForm({
    super.key,
    required this.orderId,
    required this.story,
    required this.photo,
  });

  final String orderId;
  final TextEditingController story;
  final ReportPhoto? photo;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        ProblemOrderCard(orderId: orderId),
        const SizedBox(height: 16),
        ProblemSectionCard(
          title: l10n.problemStoryTitle,
          child: ProblemStoryField(
            controller: story,
            hint: l10n.problemStoryHint,
          ),
        ),
        const SizedBox(height: 16),
        ProblemSectionCard(
          title: l10n.problemPhotoTitle,
          subtitle: l10n.problemPhotoHint,
          child: ReportPhotoField(photo: photo),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(AppIcons.info, size: 18, color: AppColors.ink500),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.problemPrivacy,
                style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
