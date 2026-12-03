import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/admin/domain/entities/managed_offer.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_offers_cubit.dart';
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
  bool _saving = false;

  @override
  void dispose() {
    _titleEn.dispose();
    _titleAr.dispose();
    _subtitleEn.dispose();
    _subtitleAr.dispose();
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
        imageUrl: _start.imageUrl.isEmpty
            ? 'assets/images/home/offer_pizza.png'
            : _start.imageUrl,
        active: _active,
        storeId: context.read<AdminOffersCubit>().storeId,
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
            AppTextField(
              label: l10n.adminTitleEn,
              hint: '',
              controller: _titleEn,
            ),
            AppTextField(
              label: l10n.adminTitleAr,
              hint: '',
              controller: _titleAr,
            ),
            AppTextField(
              label: l10n.adminSubtitleEn,
              hint: '',
              controller: _subtitleEn,
            ),
            AppTextField(
              label: l10n.adminSubtitleAr,
              hint: '',
              controller: _subtitleAr,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.adminOfferActive),
              value: _active,
              onChanged: (value) => setState(() => _active = value),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                label: l10n.adminSave,
                isLoading: _saving,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
