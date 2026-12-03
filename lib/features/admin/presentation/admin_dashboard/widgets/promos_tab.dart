import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_swipe_to_delete.dart';
import 'package:hetta/features/admin/domain/entities/promo_code.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/promos_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/promo_editor_sheet.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/staff_list_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// Promo codes: tap to edit, swipe to delete, + to add.
class PromosTab extends StatelessWidget {
  const PromosTab({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PromosCubit cubit = context.read<PromosCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-promo',
        onPressed: () => PromoEditorSheet.show(context),
        icon: const Icon(AppIcons.add),
        label: Text(l10n.promoAdd),
      ),
      body: RefreshIndicator(
        onRefresh: () => cubit.load(silent: true),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            BlocBuilder<PromosCubit, LoadState<List<PromoCode>>>(
              builder: (context, state) => AppLoadStateView<List<PromoCode>>(
                state: state,
                loading: const StaffListSkeleton(),
                onRetry: cubit.load,
                isEmpty: (items) => items.isEmpty,
                empty: AppEmptyView(
                  icon: AppIcons.promo,
                  message: l10n.promoEmpty,
                ),
                builder: (items) => Column(
                  children: [
                    for (final PromoCode promo in items)
                      AppSwipeToDelete(
                        itemKey: ValueKey('promo-${promo.code}'),
                        onDelete: () async {
                          final failure = await cubit.delete(promo.code);
                          if (failure != null && context.mounted) {
                            AppSnackBar.error(
                              context,
                              failureMessage(l10n, failure),
                            );
                          }
                        },
                        child: Card(
                          child: ListTile(
                            leading: const Icon(AppIcons.promo),
                            title: Text(promo.code),
                            subtitle: Text(
                              promo.onDelivery
                                  ? l10n.promoOffDelivery(promo.percentOff)
                                  : l10n.promoOffItems(promo.percentOff),
                            ),
                            trailing: Text(
                              promo.maxUses == null
                                  ? '${promo.used}'
                                  : '${promo.used}/${promo.maxUses}',
                            ),
                            onTap: () =>
                                PromoEditorSheet.show(context, promo: promo),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
