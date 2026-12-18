import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/catalog/domain/entities/store_page.dart';
import 'package:hetta/features/catalog/presentation/category_products/widgets/product_list.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_actions_row.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_amenities.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_cover_header.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_order_by_text_card.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_pictures_section.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_section_tabs.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_summary.dart';
import 'package:hetta/features/catalog/presentation/store/widgets/store_top_buttons.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:material_ui/material_ui.dart';

/// A restaurant's page once loaded: the cover, what it is and where, quick
/// actions, "write your order", its menu and photos, amenities and the
/// products it sells in the app.
class StorePageBody extends StatelessWidget {
  const StorePageBody({super.key, required this.page});

  final StorePage page;

  PartnerPlace get _store => page.store;

  Future<void> _open(BuildContext context, Future<bool> Function() link) async {
    final String failed = AppLocalizations.of(context).storeLinkFailed;
    if (!await link() && context.mounted) AppSnackBar.error(context, failed);
  }

  void _share(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final String link = ExternalLinks.mapLink(
      _store.point.latitude,
      _store.point.longitude,
    ).toString();
    _open(
      context,
      () => ExternalLinks.share(l10n.storeShareText(link, _store.name(lang))),
    );
  }

  void _add(BuildContext context, Product product) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CartCubit cart = context.read<CartCubit>();
    if (cart.isFromAnotherStore(product)) {
      AppSnackBar.error(context, l10n.cartOtherStore);
      return;
    }
    cart.add(product);
    AppSnackBar.success(context, l10n.productAdded);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: StoreCoverHeader(store: _store)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              sliver: SliverList.list(
                children: [
                  StoreSummary(store: _store, distanceKm: page.distanceKm),
                  const SizedBox(height: 16),
                  StoreActionsRow(
                    onLocation: () => _open(
                      context,
                      () => ExternalLinks.directions(
                        latitude: _store.point.latitude,
                        longitude: _store.point.longitude,
                      ),
                    ),
                    onCall: _store.phone.isEmpty
                        ? null
                        : () => _open(
                            context,
                            () => ExternalLinks.call(_store.phone),
                          ),
                    onShare: () => _share(context),
                  ),
                  const SizedBox(height: 12),
                  StoreOrderByTextCard(
                    placeName: _store.name(lang),
                    onTap: () =>
                        context.pushNamed(RouteNames.newRequest, extra: _store),
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: StoreSectionTabs(
                sections: [
                  if (page.products.isNotEmpty)
                    (
                      l10n.storeProducts,
                      ProductList(
                        products: page.products,
                        onOpen: (product) => context.pushNamed(
                          RouteNames.product,
                          pathParameters: {'productId': product.id},
                        ),
                        onAdd: (product) => _add(context, product),
                      ),
                    ),
                  if (_store.menuImages.isNotEmpty)
                    (
                      l10n.storeMenu,
                      StorePicturesSection(
                        title: l10n.storeMenu,
                        images: _store.menuImages,
                        tall: true,
                        titled: false,
                      ),
                    ),
                  if (_store.galleryImages.isNotEmpty)
                    (
                      l10n.storeGallery,
                      StorePicturesSection(
                        title: l10n.storeGallery,
                        images: _store.galleryImages,
                        titled: false,
                      ),
                    ),
                  if (_store.amenities.isNotEmpty)
                    (
                      l10n.storeAmenities,
                      StoreAmenities(keys: _store.amenities, titled: false),
                    ),
                ],
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
        StoreTopButtons(
          shareTooltip: l10n.storeShare,
          onShare: () => _share(context),
        ),
      ],
    );
  }
}
