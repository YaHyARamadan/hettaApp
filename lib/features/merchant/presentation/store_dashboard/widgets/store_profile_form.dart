import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/cubit/store_profile_cubit.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';
import 'package:hetta/core/widgets/app_field_group.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/widgets/store_hours_fields.dart';
import 'package:material_ui/material_ui.dart';

class StoreProfileForm extends StatefulWidget {
  const StoreProfileForm({super.key, required this.store});

  final PartnerPlace store;

  @override
  State<StoreProfileForm> createState() => _StoreProfileFormState();
}

class _StoreProfileFormState extends State<StoreProfileForm> {
  late final PartnerPlace _s = widget.store;
  late final TextEditingController _nameEn = TextEditingController(
    text: _s.nameEn,
  );
  late final TextEditingController _nameAr = TextEditingController(
    text: _s.nameAr,
  );
  late final TextEditingController _descEn = TextEditingController(
    text: _s.descriptionEn,
  );
  late final TextEditingController _descAr = TextEditingController(
    text: _s.descriptionAr,
  );
  late final TextEditingController _phone = TextEditingController(
    text: _s.phone,
  );
  late final TextEditingController _email = TextEditingController(
    text: _s.email,
  );
  late final TextEditingController _opens = TextEditingController(
    text: _s.opensAt,
  );
  late final TextEditingController _closes = TextEditingController(
    text: _s.closesAt,
  );
  late GeoPoint _point = _s.point;
  late String _address = _s.address;
  late bool _accepts = _s.acceptsOrders;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [
      _nameEn,
      _nameAr,
      _descEn,
      _descAr,
      _phone,
      _email,
      _opens,
      _closes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick() async {
    final PickupPoint? picked = await context.pushNamed<PickupPoint>(
      RouteNames.pickPlace,
    );
    if (picked != null && mounted) {
      setState(() {
        _point = picked.point;
        _address = picked.label;
      });
    }
  }

  String _time(String text) {
    final RegExpMatch? m = RegExp(r'^(\d{1,2}):(\d{2})$')
        .firstMatch(text.trim());
    return m == null ? '' : '${m.group(1)!.padLeft(2, '0')}:${m.group(2)}';
  }

  Future<void> _save() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    final failure = await context.read<StoreProfileCubit>().save(
      _s.copyWith(
        nameEn: _nameEn.text,
        nameAr: _nameAr.text,
        address: _address,
        point: _point,
        phone: _phone.text,
        email: _email.text,
        descriptionEn: _descEn.text,
        descriptionAr: _descAr.text,
        opensAt: _time(_opens.text),
        closesAt: _time(_closes.text),
        acceptsOrders: _accepts,
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    failure == null
        ? AppSnackBar.success(context, l10n.adminSaved)
        : AppSnackBar.error(context, failureMessage(l10n, failure));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        AppFieldGroup(
          fields: [
            (l10n.adminNameEn, _nameEn),
            (l10n.adminNameAr, _nameAr),
            (l10n.adminDescriptionEn, _descEn),
            (l10n.adminDescriptionAr, _descAr),
          ],
        ),
        AppTextField(
          label: l10n.adminPhone,
          hint: '',
          controller: _phone,
          keyboardType: TextInputType.phone,
        ),
        AppTextField(
          label: l10n.emailLabel,
          hint: l10n.emailHint,
          controller: _email,
        ),
        StoreHoursFields(opens: _opens, closes: _closes),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _pick,
          icon: const Icon(AppIcons.location),
          label: Text(_address.isEmpty ? l10n.placesPickOnMap : _address),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.storeAcceptsOrders),
          value: _accepts,
          onChanged: (value) => setState(() => _accepts = value),
        ),
        AppButton(label: l10n.adminSave, isLoading: _saving, onPressed: _save),
      ],
    );
  }
}
