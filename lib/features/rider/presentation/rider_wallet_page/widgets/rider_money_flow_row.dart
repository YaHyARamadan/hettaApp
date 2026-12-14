import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// One line of the money flow: what it is, how much, and a bar showing
/// its share against the biggest line.
class RiderMoneyFlowRow extends StatelessWidget {
  const RiderMoneyFlowRow({
    super.key,
    required this.icon,
    required this.label,
    required this.amount,
    required this.fraction,
    required this.tint,
  });

  final IconData icon;
  final String label;

  /// The amount as shown, with its sign when it moved the wallet.
  final String amount;

  /// 0 to 1.
  final double fraction;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final Color tone = AppColors.readableOn(AppColors.surface, tint);
    final bool still = MediaQuery.of(context).disableAnimations;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.tintFill(tint),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: tone),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(color: AppColors.ink900),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                amount,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.ink100,
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: AlignmentDirectional.centerStart,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: fraction.clamp(0, 1)),
              duration: Duration(milliseconds: still ? 0 : 700),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => FractionallySizedBox(
                widthFactor: value,
                child: Container(
                  decoration: BoxDecoration(
                    color: tone,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
