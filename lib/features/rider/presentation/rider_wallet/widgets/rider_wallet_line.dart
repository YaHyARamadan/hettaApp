import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// One line on the wallet card about what to do next, with an optional
/// action at its end. [alert] outlines it in red: the rider cannot work.
class RiderWalletLine extends StatelessWidget {
  const RiderWalletLine({
    super.key,
    required this.icon,
    required this.text,
    this.alert = false,
    this.action,
  });

  final IconData icon;
  final String text;
  final bool alert;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final Color red = AppColors.readableOn(AppColors.surface, AppColors.error);
    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.fromSTEB(
        12,
        10,
        action == null ? 12 : 4,
        10,
      ),
      decoration: BoxDecoration(
        color: AppColors.line,
        borderRadius: BorderRadius.circular(14),
        border: alert ? Border.all(color: red, width: 1.5) : null,
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: alert ? red : AppColors.primaryInk),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.body.copyWith(
                color: AppColors.ink900,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
