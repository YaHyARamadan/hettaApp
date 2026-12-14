import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/reports/domain/entities/report_photo.dart';
import 'package:hetta/features/reports/presentation/order_problem/cubit/order_problem_cubit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// One photo or screenshot of the problem: a tile to pick it, then its
/// preview with a button to take it off.
class ReportPhotoField extends StatelessWidget {
  const ReportPhotoField({super.key, required this.photo});

  final ReportPhoto? photo;

  Future<void> _pick(BuildContext context) async {
    final OrderProblemCubit cubit = context.read<OrderProblemCubit>();
    // Smaller and lighter: a screenshot stays readable at this size.
    final XFile? picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (picked == null) return;
    final String name = picked.name.toLowerCase();
    cubit.attach(
      ReportPhoto(
        bytes: await picked.readAsBytes(),
        extension: name.endsWith('.png')
            ? 'png'
            : name.endsWith('.webp')
            ? 'webp'
            : 'jpg',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final BorderRadius radius = BorderRadius.circular(16);
    if (photo case final ReportPhoto picked?) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: radius,
            child: Image.memory(
              picked.bytes,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              semanticLabel: l10n.problemPhotoTitle,
            ),
          ),
          PositionedDirectional(
            top: 8,
            end: 8,
            child: IconButton.filled(
              tooltip: l10n.problemPhotoRemove,
              onPressed: context.read<OrderProblemCubit>().removePhoto,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.action,
                foregroundColor: AppColors.onAction,
              ),
              icon: const Icon(AppIcons.close),
            ),
          ),
        ],
      );
    }
    return Material(
      color: AppColors.surfaceCream,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: () => _pick(context),
        child: SizedBox(
          height: 96,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(AppIcons.camera, color: AppColors.onSurface),
              const SizedBox(height: 6),
              Text(
                l10n.problemPhotoAdd,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
