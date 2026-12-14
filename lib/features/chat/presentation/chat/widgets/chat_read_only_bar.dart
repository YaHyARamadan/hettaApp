import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// In place of the input bar while an admin reviews a chat.
class ChatReadOnlyBar extends StatelessWidget {
  const ChatReadOnlyBar({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.inkSolid,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(AppIcons.shield, color: AppColors.primary, size: 18),
          const SizedBox(width: 8),
          Text(
            AppLocalizations.of(context).chatReadOnly,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.onSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}
