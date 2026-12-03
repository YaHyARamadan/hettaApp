import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_bottom_action_bar.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:hetta/features/admin/presentation/product_editor/cubit/product_editor_cubit.dart';
import 'package:hetta/features/admin/presentation/product_editor/cubit/product_editor_state.dart';
import 'package:hetta/features/admin/presentation/product_editor/widgets/product_picture_field.dart';
import 'package:material_ui/material_ui.dart';

/// The product form: picture, names, descriptions, category, prices and
/// "popular".
class ProductEditorView extends StatefulWidget {
  const ProductEditorView({super.key, required this.product});

  final ManagedProduct product;

  @override
  State<ProductEditorView> createState() => _ProductEditorViewState();
}

String _egp(int? piasters) =>
    piasters == null ? '' : (piasters / 100).toStringAsFixed(2);

int? _piasters(String text) {
  final double? value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value == null ? null : (value * 100).round();
}

class _ProductEditorViewState extends State<ProductEditorView> {
  late final ManagedProduct _p = widget.product;
  late final TextEditingController _nameEn = TextEditingController(
    text: _p.nameEn,
  );
  late final TextEditingController _nameAr = TextEditingController(
    text: _p.nameAr,
  );
  late final TextEditingController _descEn = TextEditingController(
    text: _p.descriptionEn,
  );
  late final TextEditingController _descAr = TextEditingController(
    text: _p.descriptionAr,
  );
  late final TextEditingController _price = TextEditingController(
    text: _p.isNew ? '' : _egp(_p.priceInPiasters),
  );
  late final TextEditingController _oldPrice = TextEditingController(
    text: _egp(_p.originalPriceInPiasters),
  );
  late String _categoryId = _p.categoryId;
  late bool _popular = _p.isPopular;

  @override
  void dispose() {
    for (final c in [_nameEn, _nameAr, _descEn, _descAr, _price, _oldPrice]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    context.read<ProductEditorCubit>().save(
      ManagedProduct(
        id: _p.id,
        categoryId: _categoryId,
        nameEn: _nameEn.text,
        nameAr: _nameAr.text,
        descriptionEn: _descEn.text,
        descriptionAr: _descAr.text,
        priceInPiasters: _piasters(_price.text) ?? 0,
        originalPriceInPiasters: _piasters(_oldPrice.text),
        isPopular: _popular,
        storeId: _p.storeId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<ProductEditorCubit, ProductEditorState>(
      listenWhen: (a, b) =>
          b.saved || (b.failure != null && a.failure != b.failure),
      listener: (context, state) {
        if (state.saved) {
          AppSnackBar.success(context, l10n.adminSaved);
          context.pop(true);
        } else if (state.failure case final Failure failure) {
          AppSnackBar.error(
            context,
            failure is ValidationFailure
                ? l10n.adminInvalidProduct
                : failureMessage(l10n, failure),
          );
        }
      },
      builder: (context, state) => Scaffold(
        backgroundColor: Colors.transparent,
        bottomNavigationBar: AppBottomActionBar(
          child: AppButton(
            label: l10n.adminSave,
            isLoading: state.isSaving,
            onPressed: state.isUploading ? null : _save,
          ),
        ),
        body: AppGradientBackground(
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                AppBackHeader(
                  title: _p.isNew
                      ? l10n.adminAddProduct
                      : l10n.adminEditProduct,
                ),
                const ProductPictureField(),
                const SizedBox(height: 12),
                AppTextField(
                  label: l10n.adminNameEn,
                  hint: '',
                  controller: _nameEn,
                ),
                AppTextField(
                  label: l10n.adminNameAr,
                  hint: '',
                  controller: _nameAr,
                ),
                AppTextField(
                  label: l10n.adminDescriptionEn,
                  hint: '',
                  controller: _descEn,
                ),
                AppTextField(
                  label: l10n.adminDescriptionAr,
                  hint: '',
                  controller: _descAr,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: state.categories.any((c) => c.id == _categoryId)
                      ? _categoryId
                      : null,
                  decoration: InputDecoration(labelText: l10n.adminCategory),
                  items: [
                    for (final category in state.categories)
                      DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                  ],
                  onChanged: (value) => _categoryId = value ?? '',
                ),
                const SizedBox(height: 8),
                AppTextField(
                  label: l10n.adminPrice,
                  hint: '0.00',
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                AppTextField(
                  label: l10n.adminOldPrice,
                  hint: '',
                  controller: _oldPrice,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.adminPopular),
                  value: _popular,
                  onChanged: (value) => setState(() => _popular = value),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
