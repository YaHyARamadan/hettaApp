import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/features/admin/presentation/product_editor/cubit/product_editor_cubit.dart';
import 'package:hetta/features/admin/presentation/product_editor/cubit/product_editor_state.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// The product picture; tapping it picks a new one from the gallery and
/// uploads it.
class ProductPictureField extends StatelessWidget {
  const ProductPictureField({super.key});

  Future<void> _pick(BuildContext context) async {
    final ProductEditorCubit cubit = context.read<ProductEditorCubit>();
    final XFile? picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null) return;
    final String extension = picked.name.toLowerCase().endsWith('.png')
        ? 'png'
        : 'jpg';
    await cubit.uploadPicture(await picked.readAsBytes(), extension: extension);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<ProductEditorCubit, ProductEditorState>(
      buildWhen: (a, b) =>
          a.imageUrl != b.imageUrl || a.isUploading != b.isUploading,
      builder: (context, state) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: state.isUploading ? null : () => _pick(context),
        child: Ink(
          height: 160,
          decoration: BoxDecoration(
            color: AppColors.surfaceCream,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (state.imageUrl.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: AppNetworkImage(
                    source: state.imageUrl,
                    fit: BoxFit.contain,
                  ),
                )
              else
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(AppIcons.camera, size: 36),
                    Text(l10n.adminChoosePicture),
                  ],
                ),
              if (state.isUploading) const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
