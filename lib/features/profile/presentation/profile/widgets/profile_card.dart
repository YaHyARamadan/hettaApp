import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/profile/domain/entities/user_profile.dart';
import 'package:material_ui/material_ui.dart';

/// The user's photo, name and email, with the edit button.
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    super.key,
    required this.profile,
    required this.onEditFinished,
  });

  final UserProfile profile;
  final VoidCallback onEditFinished;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = profile.fullName.isEmpty
        ? l10n.profileGuestName
        : profile.fullName;
    return AppSurfaceCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipOval(
            child: ColoredBox(
              color: AppColors.primary,
              child: AppNetworkImage(
                source: profile.avatarUrl,
                width: 72,
                height: 72,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  profile.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () async {
                    await context.pushNamed(RouteNames.editProfile);
                    onEditFinished();
                  },
                  icon: const Icon(AppIcons.edit, size: 16),
                  label: Text(l10n.profileEditProfile),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onSurface,
                    minimumSize: const Size(0, 48),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
