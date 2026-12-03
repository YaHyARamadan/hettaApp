import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_confirm_dialog.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_swipe_to_delete.dart';
import 'package:hetta/features/admin/domain/entities/managed_offer.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_offers_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/managed_offer_tile.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/offer_editor_sheet.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/staff_list_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// The home banner offers: tap to edit, swipe to delete, + to add.
class AdminOffersTab extends StatelessWidget {
  const AdminOffersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AdminOffersCubit cubit = context.read<AdminOffersCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-offer',
        onPressed: () => OfferEditorSheet.show(context),
        icon: const Icon(AppIcons.add),
        label: Text(l10n.adminAddOffer),
      ),
      body: RefreshIndicator(
        onRefresh: () => cubit.load(silent: true),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            BlocBuilder<AdminOffersCubit, LoadState<List<ManagedOffer>>>(
              builder: (context, state) => AppLoadStateView<List<ManagedOffer>>(
                state: state,
                loading: const StaffListSkeleton(),
                onRetry: cubit.load,
                isEmpty: (items) => items.isEmpty,
                empty: AppEmptyView(
                  icon: AppIcons.offer,
                  message: l10n.adminNoOffers,
                ),
                builder: (items) => Column(
                  children: [
                    for (final ManagedOffer offer in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppSwipeToDelete(
                          itemKey: ValueKey('offer-${offer.id}'),
                          confirm: () => AppConfirmDialog.show(
                            context,
                            title: l10n.adminDeleteOfferTitle,
                            message: l10n.adminDeleteBody,
                            confirmLabel: l10n.adminDelete,
                            icon: AppIcons.delete,
                            destructive: true,
                          ),
                          onDelete: () async {
                            final failure = await cubit.delete(offer.id);
                            if (failure != null && context.mounted) {
                              AppSnackBar.error(
                                context,
                                failureMessage(l10n, failure),
                              );
                            }
                          },
                          child: ManagedOfferTile(
                            offer: offer,
                            onTap: () =>
                                OfferEditorSheet.show(context, offer: offer),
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
