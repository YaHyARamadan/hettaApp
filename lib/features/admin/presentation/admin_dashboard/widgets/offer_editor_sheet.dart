import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/core/widgets/app_field_group.dart';
import 'package:hetta/features/admin/domain/entities/managed_offer.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_offers_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/offer_picture_field.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/offer_switches.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/offer_theme_picker.dart';
import 'package:hetta/shared/domain/entities/offer.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Adds or edits an offer in a bottom sheet.
class OfferEditorSheet extends StatefulWidget {
  const OfferEditorSheet({super.key, this.offer});

  final ManagedOffer? offer;

  static Future<void> show(BuildContext context, {ManagedOffer? offer}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => BlocProvider.value(
          value: context.read<AdminOffersCubit>(),
          child: OfferEditorSheet(offer: offer),
        ),
      );

  @override
  State<OfferEditorSheet> createState() => _OfferEditorSheetState();
}

class _OfferEditorSheetState extends State<OfferEditorSheet> {
  late final ManagedOffer _start = widget.offer ?? const ManagedOffer();
  late final TextEditingController _titleEn = TextEditingController(
    text: _start.titleEn,
  );
  late final TextEditingController _titleAr = TextEditingController(
    text: _start.titleAr,
  );
  late final TextEditingController _subtitleEn = TextEditingController(
    text: _start.subtitleEn,
  );
  late final TextEditingController _subtitleAr = TextEditingController(
    text: _start.subtitleAr,
  );
  late bool _active = _start.active;
  late bool _featured = _start.featured;
  late OfferTheme _theme = _start.theme;
  late String _imageUrl = _start.imageUrl;
  late final TextEditingController _priority = TextEditingController(
    text: '${_start.priority}',
  );
  bool _saving = false;
  bool _uploading = false;

  @override
  void dispose() {
    _titleEn.dispose();
    _titleAr.dispose();
    _subtitleEn.dispose();
    _subtitleAr.dispose();
    _priority.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    final Failure? failure = await context.read<AdminOffersCubit>().save(
      ManagedOffer(
        id: _start.id,
        titleEn: _titleEn.text,
        titleAr: _titleAr.text,
        subtitleEn: _subtitleEn.text,
        subtitleAr: _subtitleAr.text,
        imageUrl: _imageUrl,
        active: _active,
        storeId: context.read<AdminOffersCubit>().storeId,
        featured: _featured,
        theme: _theme,
        priority: (int.tryParse(_priority.text.trim()) ?? 0).clamp(0, 100),
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (failure == null) {
      Navigator.of(context).pop();
      AppSnackBar.success(context, l10n.adminSaved);
    } else {
      AppSnackBar.error(
        context,
        failure is ValidationFailure
            ? l10n.adminInvalidOffer
            : failureMessage(l10n, failure),
      );
    }
  }

  Future<void> _upload(XFile picked) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AdminOffersCubit cubit = context.read<AdminOffersCubit>();
    setState(() => _uploading = true);
    final String extension = picked.name.toLowerCase().endsWith('.png')
        ? 'png'
        : 'jpg';
    final ({String? url, Failure? failure}) result = await cubit.uploadPicture(
      await picked.readAsBytes(),
      extension: extension,
    );
    if (!mounted) return;
    setState(() => _uploading = false);
    if (result.failure case final Failure failure) {
      AppSnackBar.error(context, failureMessage(l10n, failure));
    } else if (result.url case final String url) {
      setState(() => _imageUrl = url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OfferPictureField(
              imageUrl: _imageUrl,
              isUploading: _uploading,
              onPicked: _upload,
            ),
            const SizedBox(height: 12),
            AppFieldGroup(
              fields: [
                (l10n.adminTitleEn, _titleEn),
                (l10n.adminTitleAr, _titleAr),
                (l10n.adminSubtitleEn, _subtitleEn),
                (l10n.adminSubtitleAr, _subtitleAr),
              ],
            ),
            const SizedBox(height: 12),
            OfferThemePicker(
              selected: _theme,
              onChanged: (theme) => setState(() => _theme = theme),
            ),
            AppTextField(
              label: l10n.adminOfferPriority,
              hint: '0',
              controller: _priority,
              keyboardType: TextInputType.number,
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l10n.adminOfferPriorityHint,
                style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
              ),
            ),
            OfferSwitches(
              featured: _featured,
              active: _active,
              onFeatured: (value) => setState(() => _featured = value),
              onActive: (value) => setState(() => _active = value),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                label: l10n.adminSave,
                isLoading: _saving,
                onPressed: _uploading ? null : _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
