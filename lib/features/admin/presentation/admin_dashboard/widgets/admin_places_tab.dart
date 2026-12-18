import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_confirm_dialog.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_swipe_to_delete.dart';
import 'package:hetta/features/admin/data/admin_service.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/place_editor_sheet.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/staff_list_skeleton.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/store_owner_sheet.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/features/places/presentation/cubit/places_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Partner places: add with their map location, edit, swipe to delete.
class AdminPlacesTab extends StatelessWidget {
  const AdminPlacesTab({super.key});

  /// Pictures go to the place's own folder; a new place's to the shared one.
  static PlacePictureUpload _uploader(String? placeId) =>
      (bytes, extension) => AdminService().uploadPicture(
        bytes,
        extension: extension,
        storeId: placeId,
      );

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PlacesCubit()..load(),
    child: Builder(
      builder: (context) {
        final AppLocalizations l10n = AppLocalizations.of(context);
        final PlacesCubit cubit = context.read<PlacesCubit>();
        final String lang = Localizations.localeOf(context).languageCode;
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'add-place',
            onPressed: () =>
                PlaceEditorSheet.show(context, upload: _uploader(null)),
            icon: const Icon(AppIcons.add),
            label: Text(l10n.placesAdd),
          ),
          body: RefreshIndicator(
            onRefresh: () => cubit.load(silent: true),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                BlocBuilder<PlacesCubit, LoadState<List<PartnerPlace>>>(
                  builder: (context, state) =>
                      AppLoadStateView<List<PartnerPlace>>(
                        state: state,
                        loading: const StaffListSkeleton(),
                        onRetry: cubit.load,
                        isEmpty: (items) => items.isEmpty,
                        empty: AppEmptyView(
                          icon: AppIcons.storefront,
                          message: l10n.placesEmpty,
                        ),
                        builder: (items) => Column(
                          children: [
                            for (final PartnerPlace place in items)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: AppSwipeToDelete(
                                  itemKey: ValueKey('place-${place.id}'),
                                  confirm: () => AppConfirmDialog.show(
                                    context,
                                    title: l10n.placesDeleteTitle,
                                    message: l10n.adminDeleteBody,
                                    confirmLabel: l10n.adminDelete,
                                    destructive: true,
                                  ),
                                  onDelete: () async {
                                    final failure = await cubit.delete(
                                      place.id,
                                    );
                                    if (failure != null && context.mounted) {
                                      AppSnackBar.error(
                                        context,
                                        failureMessage(l10n, failure),
                                      );
                                    }
                                  },
                                  child: Card(
                                    child: ListTile(
                                      leading: const Icon(AppIcons.storefront),
                                      title: Text(place.name(lang)),
                                      subtitle: Text(
                                        '${place.categoryId} · ${place.address}',
                                      ),
                                      onTap: () => PlaceEditorSheet.show(
                                        context,
                                        place: place,
                                        upload: _uploader(place.id),
                                      ),
                                      // Store owner accounts are the main
                                      // admin's, not a company manager's.
                                      trailing:
                                          AppServices.session.role == 'manager'
                                          ? null
                                          : IconButton(
                                              tooltip: l10n.storeCreateOwner,
                                              icon: const Icon(
                                                Icons.person_add_alt_1,
                                              ),
                                              onPressed: () =>
                                                  StoreOwnerSheet.show(
                                                    context,
                                                    storeId: place.id,
                                                  ),
                                            ),
                                    ),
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
      },
    ),
  );
}
