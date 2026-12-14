import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The frame of a card in the chat (a price or a payment): an icon badge,
/// a title, the time, its content and an optional row of answers. It slides
/// up when it arrives.
class ChatCardFrame extends StatelessWidget {
  const ChatCardFrame({
    super.key,
    required this.icon,
    required this.title,
    required this.sentAt,
    required this.child,
    this.accent = AppColors.primary,
    this.actions,
  });

  final IconData icon;
  final String title;
  final DateTime sentAt;
  final Widget child;
  final Color accent;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final String time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(sentAt));
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - t)),
          child: child,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.onSurface, width: 1.5),
          boxShadow: [
            BoxShadow(color: AppColors.onSurface, offset: Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: AppColors.onSurface),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    time,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.ink500,
                    ),
                  ),
                ],
              ),
            ),
            Padding(padding: const EdgeInsets.all(12), child: child),
            if (actions case final Widget row)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: row,
              ),
          ],
        ),
      ),
    );
  }
}
