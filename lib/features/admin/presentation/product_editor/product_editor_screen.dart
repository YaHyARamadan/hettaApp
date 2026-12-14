import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:hetta/features/admin/presentation/product_editor/cubit/product_editor_cubit.dart';
import 'package:hetta/features/admin/presentation/product_editor/widgets/product_editor_view.dart';
import 'package:material_ui/material_ui.dart';

class ProductEditorScreen extends StatelessWidget {
  const ProductEditorScreen({super.key, this.product});

  /// The product to edit; null adds a new one.
  final ManagedProduct? product;

  @override
  Widget build(BuildContext context) {
    // Read here, not in `create`: a provider's create may not depend on
    // inherited widgets.
    final String languageCode = Localizations.localeOf(context).languageCode;
    return BlocProvider(
      create: (_) =>
          getIt<ProductEditorCubit>()
            ..start(languageCode, imageUrl: product?.imageUrl ?? ''),
      child: ProductEditorView(product: product ?? const ManagedProduct()),
    );
  }
}
