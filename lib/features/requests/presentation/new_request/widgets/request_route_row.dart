import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// One end of the trip: "From" or "To", the chosen place (or what to pick
/// when none is chosen yet) and a chevron to change it.
class RequestRouteRow extends StatelessWidget {
  const RequestRouteRow({
    super.key,
    required this.icon,
    required this.caption,
    required this.value,
    required this.placeholder,
    required this.onTap,
  });

  final IconData icon;
  final String caption;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String? chosen = value;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(icon, color: AppColors.onSurface),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      caption,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.ink500,
                      ),
                    ),
                    Text(
                      chosen ?? placeholder,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: chosen == null
                            ? AppColors.ink700
                            : AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(AppIcons.chevronForward, color: AppColors.ink500),
            ],
          ),
        ),
      ),
    );
  }
}
