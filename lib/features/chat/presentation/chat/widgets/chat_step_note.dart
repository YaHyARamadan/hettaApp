import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/presentation/rider_step_text.dart';
import 'package:material_ui/material_ui.dart';

/// A rider step in the chat, centered like a date line: an icon, what the
/// rider did and when. It pops in when it arrives.
class ChatStepNote extends StatelessWidget {
  const ChatStepNote({super.key, required this.step, required this.sentAt});

  final RiderStep step;
  final DateTime sentAt;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(sentAt));
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.85, end: 1),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.onSurface, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(step.icon, size: 18, color: AppColors.onSurface),
              const SizedBox(width: 6),
              Text(
                '${l10n.roleRider}: ${step.done(l10n)}',
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                time,
                style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
