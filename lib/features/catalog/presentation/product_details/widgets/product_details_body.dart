import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/features/catalog/presentation/product_details/cubit/product_details_cubit.dart';
import 'package:hetta/features/catalog/presentation/product_details/cubit/product_details_state.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/add_on_selector.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/product_image_header.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/product_info_section.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/product_note_field.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/product_store_tile.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/size_selector.dart';
import 'package:material_ui/material_ui.dart';

/// The scrolling content of a loaded product: image, info, the store it
/// comes from, size, add-ons and a note; how many sits by the add button.
class ProductDetailsBody extends StatelessWidget {
  const ProductDetailsBody({super.key, required this.state});

  final ProductDetailsLoaded state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ProductDetailsCubit cubit = context.read<ProductDetailsCubit>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        ProductImageHeader(product: state.details.product),
        const SizedBox(height: 12),
        ProductInfoSection(product: state.details.product),
        if (state.details.store case final store?) ...[
          const SizedBox(height: 16),
          ProductStoreTile(store: store),
        ],
        if (state.details.sizes.isNotEmpty) ...[
          const SizedBox(height: 12),
          AppSectionHeader(title: l10n.productSize),
          SizeSelector(
            sizes: state.details.sizes,
            selectedId: state.selectedSizeId,
            onSelected: cubit.selectSize,
          ),
        ],
        if (state.details.addOns.isNotEmpty) ...[
          const SizedBox(height: 12),
          AppSectionHeader(title: l10n.productAddOns),
          AddOnSelector(
            addOns: state.details.addOns,
            selectedIds: state.selectedAddOnIds,
            onToggle: cubit.toggleAddOn,
          ),
        ],
        const SizedBox(height: 12),
        AppSectionHeader(title: l10n.productNoteTitle),
        ProductNoteField(initial: state.note, onChanged: cubit.setNote),
      ],
    );
  }
}
