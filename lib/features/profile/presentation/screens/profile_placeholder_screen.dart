import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:hetta/features/auth/domain/usecases/logout_usecase.dart';
import 'package:material_ui/material_ui.dart';

class ProfilePlaceholderScreen extends StatelessWidget {
  const ProfilePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.primary,
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
        child: Column(
          children: [
            Row(
              children: [
                const HettaLogo(
                  width: 62,
                  height: 48,
                  excludeFromSemantics: true,
                ),
                const Spacer(),
                const Icon(Icons.settings_rounded, size: 25),
              ],
            ),
            const SizedBox(height: 8),
            const _ProfileCard(),
            const SizedBox(height: 12),
            const _MemberCard(),
            const SizedBox(height: 10),
            const _ProfileMenu(),
            const SizedBox(height: 8),
            const _ProfileDeliveryBanner(),
          ],
        ),
      ),
    ),
  );
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.surfaceCream,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        ClipOval(
          child: Container(
            width: 78,
            height: 78,
            color: AppColors.primary.withValues(alpha: 0.35),
            child: Image.asset('assets/images/profile.png', fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Yahya Ramadan',
                style: AppTextStyles.title.copyWith(fontSize: 16),
              ),
              Text('yahyaramdan@gmail.com', style: AppTextStyles.caption),
              const SizedBox(height: 7),
              FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.edit_rounded, size: 14),
                label: Text(AppLocalizations.of(context).profileEditProfile),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MemberCard extends StatelessWidget {
  const _MemberCard();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.surfaceCream,
      borderRadius: BorderRadius.circular(17),
    ),
    child: Row(
      children: [
        Icon(
          Icons.workspace_premium_rounded,
          color: AppColors.primaryDeep,
          size: 30,
        ),
        SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).profileMemberTitle,
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              Text(
                AppLocalizations.of(context).profileMemberSubtitle,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        Icon(AppIcons.arrowForward, size: 18),
      ],
    ),
  );
}

class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu();

  /// Icon, label and, when the screen exists, its route name.
  static List<(IconData, String, String?)> _items(AppLocalizations l10n) => [
    (Icons.location_on_outlined, l10n.profileMyAddresses, RouteNames.addresses),
    (Icons.credit_card_rounded, l10n.profilePaymentMethods, RouteNames.payment),
    (Icons.notifications_none_rounded, l10n.profileNotifications, null),
    (Icons.headset_mic_outlined, l10n.profileHelp, null),
    (Icons.info_outline_rounded, l10n.profileAbout, null),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCream,
        borderRadius: BorderRadius.circular(17),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (IconData icon, String label, String? route) in _items(
            l10n,
          ))
            _MenuRow(
              icon: icon,
              label: label,
              onTap: route == null ? null : () => context.pushNamed(route),
            ),
          _MenuRow(
            icon: Icons.logout_rounded,
            label: l10n.profileLogOut,
            danger: true,
            // Signing out updates the session; the router then moves to login.
            onTap: () => getIt<LogoutUseCase>()(),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    this.danger = false,
    this.onTap,
  });
  final IconData icon;
  final String label;
  final bool danger;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x1A111111))),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 21,
            color: danger ? AppColors.error : AppColors.onPrimary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.body.copyWith(
                color: danger ? AppColors.error : AppColors.onPrimary,
                fontWeight: danger ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          const Icon(AppIcons.arrowForward, size: 17),
        ],
      ),
    ),
  );
}

class _ProfileDeliveryBanner extends StatelessWidget {
  const _ProfileDeliveryBanner();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 112,
    child: Stack(
      alignment: Alignment.bottomCenter,
      children: [
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 0,
          height: 74,
          child: Image.asset(
            'assets/images/Alexandria_patterns.png',
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
          ),
        ),
        PositionedDirectional(
          end: -8,
          bottom: 8,
          width: 230,
          height: 110,
          child: Image.asset(
            'assets/images/delivery_mann.png',
            fit: BoxFit.contain,
          ),
        ),
      ],
    ),
  );
}
