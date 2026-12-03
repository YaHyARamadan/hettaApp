import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_confirm_dialog.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_swipe_to_delete.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_products_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/managed_product_tile.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/staff_list_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// The catalog: tap to edit, swipe to delete, + to add.
class AdminProductsTab extends StatelessWidget {
  const AdminProductsTab({super.key});

  Future<void> _open(BuildContext context, [ManagedProduct? product]) async {
    final AdminProductsCubit cubit = context.read<AdminProductsCubit>();
    final bool? saved = await context.pushNamed<bool>(
      RouteNames.adminProduct,
      extra: product ?? ManagedProduct(storeId: cubit.storeId),
    );
    if (saved == true) await cubit.load(silent: true);
  }

  Future<bool> _confirmDelete(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppConfirmDialog.show(
      context,
      title: l10n.adminDeleteProductTitle,
      message: l10n.adminDeleteBody,
      confirmLabel: l10n.adminDelete,
      icon: AppIcons.delete,
      destructive: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AdminProductsCubit cubit = context.read<AdminProductsCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-product',
        onPressed: () => _open(context),
        icon: const Icon(AppIcons.add),
        label: Text(l10n.adminAddProduct),
      ),
      body: RefreshIndicator(
        onRefresh: () => cubit.load(silent: true),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            BlocBuilder<AdminProductsCubit, LoadState<List<ManagedProduct>>>(
              builder: (context, state) =>
                  AppLoadStateView<List<ManagedProduct>>(
                    state: state,
                    loading: const StaffListSkeleton(),
                    onRetry: cubit.load,
                    isEmpty: (items) => items.isEmpty,
                    empty: AppEmptyView(
                      icon: AppIcons.storefront,
                      message: l10n.adminNoProducts,
                    ),
                    builder: (items) => Column(
                      children: [
                        for (final ManagedProduct product in items)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: AppSwipeToDelete(
                              itemKey: ValueKey('product-${product.id}'),
                              confirm: () => _confirmDelete(context),
                              onDelete: () async {
                                final failure = await cubit.delete(product.id);
                                if (failure != null && context.mounted) {
                                  AppSnackBar.error(
                                    context,
                                    failureMessage(l10n, failure),
                                  );
                                }
                              },
                              child: ManagedProductTile(
                                product: product,
                                onTap: () => _open(context, product),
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
