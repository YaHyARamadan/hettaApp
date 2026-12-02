import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_quantity_stepper.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/features/catalog/presentation/product_details/cubit/product_details_cubit.dart';
import 'package:hetta/features/catalog/presentation/product_details/cubit/product_details_state.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/add_on_selector.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/product_image_header.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/product_info_section.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/size_selector.dart';
import 'package:material_ui/material_ui.dart';

/// The scrolling content of a loaded product: image, info, size, add-ons and
/// quantity.
class ProductDetailsBody extends StatelessWidget {
  const ProductDetailsBody({super.key, required this.state});

  final ProductDetailsLoaded state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ProductDetailsCubit cubit = context.read<ProductDetailsCubit>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        ProductImageHeader(product: state.details.product),
        const SizedBox(height: 16),
        ProductInfoSection(product: state.details.product),
        if (state.details.sizes.isNotEmpty) ...[
          const SizedBox(height: 24),
          AppSectionHeader(title: l10n.productSize),
          SizeSelector(
            sizes: state.details.sizes,
            selectedId: state.selectedSizeId,
            onSelected: cubit.selectSize,
          ),
        ],
        if (state.details.addOns.isNotEmpty) ...[
          const SizedBox(height: 24),
          AppSectionHeader(title: l10n.productAddOns),
          AddOnSelector(
            addOns: state.details.addOns,
            selectedIds: state.selectedAddOnIds,
            onToggle: cubit.toggleAddOn,
          ),
        ],
        const SizedBox(height: 24),
        AppSectionHeader(
          title: l10n.productQuantity,
          trailing: AppQuantityStepper(
            quantity: state.quantity,
            filled: true,
            onIncrement: cubit.increment,
            onDecrement: state.quantity > 1 ? cubit.decrement : null,
          ),
        ),
      ],
    );
  }
}
