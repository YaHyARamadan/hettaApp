import 'package:hetta/features/catalog/presentation/product_details/widgets/product_details_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:hetta/features/catalog/presentation/product_details/cubit/product_details_cubit.dart';
import 'package:material_ui/material_ui.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocProvider<ProductDetailsCubit>(
      create: (BuildContext context) {
        // The heart needs to know which products are already favorites.
        context.read<FavoritesCubit>().ensureLoaded(lang);
        return getIt<ProductDetailsCubit>()
          ..load(productId: productId, languageCode: lang);
      },
      child: ProductDetailsView(productId: productId),
    );
  }
}
