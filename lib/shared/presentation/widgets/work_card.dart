import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/shared/presentation/widgets/work_customer_line.dart';
import 'package:hetta/shared/presentation/widgets/work_fact_chip.dart';
import 'package:hetta/shared/presentation/widgets/work_stop_line.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's compact card for an open order or an "order anything"
/// request: what kind it is, who it is for, from where to where, how far,
/// the price and one action. Tapping it opens the whole order.
class WorkCard extends StatelessWidget {
  const WorkCard({
    super.key,
    required this.badge,
    required this.title,
    required this.from,
    required this.to,
    required this.price,
    this.customerName = '',
    this.customerRating,
    this.customerRatings = 0,
    this.facts = const [],
    this.note = '',
    this.action,
    this.onTap,
  });

  final Widget badge;
  final String title;
  final String from;
  final String to;
  final String price;
  final String customerName;
  final double? customerRating;
  final int customerRatings;

  /// Short facts (an icon and a text each), such as the distances.
  final List<(IconData, String)> facts;

  /// What the customer wrote, for a request.
  final String note;
  final Widget? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            badge,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.title.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  WorkCustomerLine(
                    name: customerName,
                    rating: customerRating,
                    ratings: customerRatings,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              price,
              style: AppTextStyles.title.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.ink900,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        WorkStopLine(icon: AppIcons.pickupPin, text: from),
        WorkStopLine(icon: AppIcons.location, text: to),
        if (note.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            note,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body.copyWith(fontStyle: FontStyle.italic),
          ),
        ],
        if (facts.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (IconData icon, String text) in facts)
                WorkFactChip(icon: icon, text: text),
            ],
          ),
        ],
        if (action case final Widget button) ...[
          const SizedBox(height: 12),
          button,
        ],
      ],
    ),
  );
}
