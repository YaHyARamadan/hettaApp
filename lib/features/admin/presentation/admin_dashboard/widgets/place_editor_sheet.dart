import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/places/places.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';
import 'package:material_ui/material_ui.dart';

/// Adds or edits a partner place; its location is picked on the map.
class PlaceEditorSheet extends StatefulWidget {
  const PlaceEditorSheet({super.key, this.place});

  final PartnerPlace? place;

  static Future<void> show(BuildContext context, {PartnerPlace? place}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => BlocProvider.value(
          value: context.read<PlacesCubit>(),
          child: PlaceEditorSheet(place: place),
        ),
      );

  @override
  State<PlaceEditorSheet> createState() => _PlaceEditorSheetState();
}

class _PlaceEditorSheetState extends State<PlaceEditorSheet> {
  late final PartnerPlace _p = widget.place ?? const PartnerPlace();
  late final TextEditingController _nameEn = TextEditingController(
    text: _p.nameEn,
  );
  late final TextEditingController _nameAr = TextEditingController(
    text: _p.nameAr,
  );
  late final TextEditingController _category = TextEditingController(
    text: _p.categoryId,
  );
  late final TextEditingController _phone = TextEditingController(
    text: _p.phone,
  );
  late final TextEditingController _email = TextEditingController(
    text: _p.email,
  );
  late String _address = _p.address;
  late GeoPoint _point = _p.point;
  late bool _active = _p.active;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_nameEn, _nameAr, _category, _phone, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickOnMap() async {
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

  Future<void> _save() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    final Failure? failure = await context.read<PlacesCubit>().save(
      PartnerPlace(
        id: _p.id,
        categoryId: _category.text.trim(),
        nameEn: _nameEn.text,
        nameAr: _nameAr.text,
        address: _address,
        point: _point,
        phone: _phone.text,
        email: _email.text,
        active: _active,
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
            ? l10n.placesInvalid
            : failureMessage(l10n, failure),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool hasPoint = _point.latitude != 0 || _point.longitude != 0;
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
              label: l10n.adminCategory,
              hint: 'food, groceries, pizza…',
              controller: _category,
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
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickOnMap,
              icon: const Icon(AppIcons.location),
              label: Text(hasPoint ? _address : l10n.placesPickOnMap),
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
