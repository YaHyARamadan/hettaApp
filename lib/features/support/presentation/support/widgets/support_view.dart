import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/support/domain/entities/support_contacts.dart';
import 'package:hetta/features/support/presentation/support/cubit/support_cubit.dart';
import 'package:hetta/features/support/presentation/support/widgets/support_contact_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The contact channels the shop has set up.
class SupportView extends StatelessWidget {
  const SupportView({super.key});

  Future<void> _open(BuildContext context, Future<bool> Function() open) async {
    final String failed = AppLocalizations.of(context).cannotOpenLink;
    if (!await open() && context.mounted) AppSnackBar.error(context, failed);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SupportCubit cubit = context.read<SupportCubit>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: BlocBuilder<SupportCubit, LoadState<SupportContacts>>(
        builder: (context, state) => AppLoadStateView<SupportContacts>(
          state: state,
          loading: const SkeletonBox(height: 140),
          onRetry: cubit.load,
          isEmpty: (contacts) => contacts.isEmpty,
          empty: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.supportNotAvailable,
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
          ),
          builder: (contacts) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.profileHelp,
                style: AppTextStyles.title.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              if (contacts.phone.isNotEmpty)
                SupportContactTile(
                  icon: AppIcons.call,
                  label: l10n.supportCall,
                  value: contacts.phone,
                  onTap: () =>
                      _open(context, () => ExternalLinks.call(contacts.phone)),
                ),
              if (contacts.whatsApp.isNotEmpty)
                SupportContactTile(
                  icon: Icons.chat_rounded,
                  label: l10n.supportWhatsApp,
                  value: contacts.whatsApp,
                  onTap: () => _open(
                    context,
                    () => ExternalLinks.whatsApp(contacts.whatsApp),
                  ),
                ),
              if (contacts.email.isNotEmpty)
                SupportContactTile(
                  icon: AppIcons.mail,
                  label: l10n.supportEmail,
                  value: contacts.email,
                  onTap: () =>
                      _open(context, () => ExternalLinks.email(contacts.email)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
