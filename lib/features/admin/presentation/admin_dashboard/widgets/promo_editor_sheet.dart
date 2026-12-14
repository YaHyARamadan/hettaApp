import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/admin/domain/entities/promo_code.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/promos_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Adds or edits a promo code. Delivery codes are Hetta's only (they cut the
/// delivery fee, also the rider's price on "order anything").
class PromoEditorSheet extends StatefulWidget {
  const PromoEditorSheet({super.key, this.promo});

  final PromoCode? promo;

  static Future<void> show(BuildContext context, {PromoCode? promo}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => BlocProvider.value(
          value: context.read<PromosCubit>(),
          child: PromoEditorSheet(promo: promo),
        ),
      );

  @override
  State<PromoEditorSheet> createState() => _PromoEditorSheetState();
}

class _PromoEditorSheetState extends State<PromoEditorSheet> {
  late final PromoCode _p = widget.promo ?? const PromoCode();
  late final TextEditingController _code = TextEditingController(text: _p.code);
  late final TextEditingController _percent = TextEditingController(
    text: '${_p.percentOff}',
  );
  late final TextEditingController _maxUses = TextEditingController(
    text: _p.maxUses?.toString() ?? '',
  );
  late bool _onDelivery = _p.onDelivery;
  late bool _active = _p.active;
  late bool _showOnHome = _p.showOnHome;
  bool _saving = false;

  @override
  void dispose() {
    _code.dispose();
    _percent.dispose();
    _maxUses.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PromosCubit cubit = context.read<PromosCubit>();
    setState(() => _saving = true);
    final Failure? failure = await cubit.save(
      PromoCode(
        code: _code.text.trim().toUpperCase(),
        percentOff: int.tryParse(_percent.text.trim()) ?? 0,
        onDelivery: cubit.storeId == null && _onDelivery,
        storeId: cubit.storeId,
        expiresAt: _p.expiresAt,
        maxUses: int.tryParse(_maxUses.text.trim()),
        used: _p.used,
        active: _active,
        showOnHome: cubit.storeId == null && _showOnHome,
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
            ? l10n.promoInvalid
            : failureMessage(l10n, failure),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool platform = context.read<PromosCubit>().storeId == null;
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: l10n.promoCode,
              hint: 'HETTA20',
              controller: _code,
            ),
            AppTextField(
              label: l10n.promoPercent,
              hint: '10',
              controller: _percent,
              keyboardType: TextInputType.number,
            ),
            AppTextField(
              label: l10n.promoMaxUses,
              hint: '',
              controller: _maxUses,
              keyboardType: TextInputType.number,
            ),
            if (platform)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.promoOnDelivery),
                value: _onDelivery,
                onChanged: (value) => setState(() => _onDelivery = value),
              ),
            if (platform)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.promoShowOnHome),
                value: _showOnHome,
                onChanged: (value) => setState(() => _showOnHome = value),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.adminOfferActive),
              value: _active,
              onChanged: (value) => setState(() => _active = value),
            ),
            AppButton(
              label: l10n.adminSave,
              isLoading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
