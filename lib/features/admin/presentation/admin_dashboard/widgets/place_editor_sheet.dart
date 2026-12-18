import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_field_group.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/offer_picture_field.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/place_amenities_field.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/place_page_fields.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/place_picture_list_field.dart';
import 'package:hetta/features/places/data/places_service.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/features/places/presentation/cubit/places_cubit.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Uploads a picture's bytes and gives back its URL.
typedef PlacePictureUpload = Future<String> Function(
  Uint8List bytes,
  String extension,
);

/// Adds or edits a partner place: who it is and where (picked on the map),
/// then what its page shows (description, hours, rating, bill for two,
/// discount, pictures and amenities).
class PlaceEditorSheet extends StatefulWidget {
  const PlaceEditorSheet({super.key, required this.upload, this.place});

  final PartnerPlace? place;
  final PlacePictureUpload upload;

  static Future<void> show(
    BuildContext context, {
    required PlacePictureUpload upload,
    PartnerPlace? place,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => BlocProvider.value(
      value: context.read<PlacesCubit>(),
      child: PlaceEditorSheet(place: place, upload: upload),
    ),
  );

  @override
  State<PlaceEditorSheet> createState() => _PlaceEditorSheetState();
}

class _PlaceEditorSheetState extends State<PlaceEditorSheet> {
  late final PartnerPlace _p = widget.place ?? const PartnerPlace();
  late final TextEditingController _nameEn = _field(_p.nameEn);
  late final TextEditingController _nameAr = _field(_p.nameAr);
  late final TextEditingController _category = _field(_p.categoryId);
  late final TextEditingController _phone = _field(_p.phone);
  late final TextEditingController _email = _field(_p.email);
  late final TextEditingController _descriptionEn = _field(_p.descriptionEn);
  late final TextEditingController _descriptionAr = _field(_p.descriptionAr);
  late final TextEditingController _opensAt = _field(_p.opensAt);
  late final TextEditingController _closesAt = _field(_p.closesAt);
  late final TextEditingController _rating = _field(
    _p.rating?.toStringAsFixed(1) ?? '',
  );
  late final TextEditingController _priceForTwo = _field(
    switch (_p.priceForTwoPiasters) {
      final int p => (p / 100).toStringAsFixed(p % 100 == 0 ? 0 : 2),
      null => '',
    },
  );
  late final TextEditingController _discount = _field(
    _p.discountPercent?.toString() ?? '',
  );
  late String _address = _p.address;
  late GeoPoint _point = _p.point;
  late bool _active = _p.active;
  late String _logoUrl = _p.logoUrl;
  late String _coverUrl = _p.coverUrl;
  late List<String> _menuImages = _p.menuImages;
  late List<String> _galleryImages = _p.galleryImages;
  late List<String> _amenities = _p.amenities;

  /// Which picture is uploading ('logo', 'cover', 'menu', 'gallery').
  String? _uploading;
  bool _saving = false;

  final List<TextEditingController> _fields = [];

  TextEditingController _field(String text) {
    final TextEditingController controller = TextEditingController(text: text);
    _fields.add(controller);
    return controller;
  }

  @override
  void dispose() {
    for (final TextEditingController c in _fields) {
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

  Future<void> _upload(
    String slot,
    XFile picked,
    void Function(String url) done,
  ) async {
    if (_uploading != null) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _uploading = slot);
    final String extension = picked.name.toLowerCase().endsWith('.png')
        ? 'png'
        : 'jpg';
    try {
      final String url = await widget.upload(
        await picked.readAsBytes(),
        extension,
      );
      if (!mounted) return;
      setState(() {
        _uploading = null;
        done(url);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _uploading = null);
      AppSnackBar.error(context, failureMessage(l10n, toFailure(error)));
    }
  }

  /// "9:30" becomes "09:30"; anything else is kept for the check to refuse.
  static String _time(String text) {
    final RegExpMatch? m = RegExp(r'^(\d{1,2}):(\d{2})$')
        .firstMatch(text.trim());
    return m == null
        ? text.trim()
        : '${m.group(1)!.padLeft(2, '0')}:${m.group(2)}';
  }

  /// Text that isn't a number becomes [invalid], out of range on purpose,
  /// so the save is refused rather than the field quietly emptied.
  static T? _number<T extends num>(
    String text,
    T? Function(double value) read,
    T invalid,
  ) {
    if (text.trim().isEmpty) return null;
    final double? value = Formatters.parseNumber(text);
    return value == null ? invalid : read(value) ?? invalid;
  }

  PartnerPlace _edited() => _p.copyWith(
    categoryId: _category.text.trim(),
    nameEn: _nameEn.text,
    nameAr: _nameAr.text,
    address: _address,
    point: _point,
    phone: _phone.text,
    email: _email.text,
    active: _active,
    descriptionEn: _descriptionEn.text.trim(),
    descriptionAr: _descriptionAr.text.trim(),
    opensAt: _time(_opensAt.text),
    closesAt: _time(_closesAt.text),
    logoUrl: _logoUrl,
    coverUrl: _coverUrl,
    rating: () =>
        _number<double>(_rating.text, (v) => (v * 10).round() / 10, -1),
    priceForTwoPiasters: () =>
        _number<int>(_priceForTwo.text, (v) => (v * 100).round(), -1),
    discountPercent: () => _number<int>(
      _discount.text,
      (v) => v == v.roundToDouble() ? v.toInt() : null,
      0,
    ),
    menuImages: _menuImages,
    galleryImages: _galleryImages,
    amenities: _amenities,
  );

  Future<void> _save() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    final Failure? failure = await context.read<PlacesCubit>().save(_edited());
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
    final bool free = _uploading == null;
    const int most = PlacesService.maxPictures;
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
            AppFieldGroup(
              fields: [
                (l10n.adminNameEn, _nameEn),
                (l10n.adminNameAr, _nameAr),
              ],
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
              label: Text(
                _point.latitude != 0 || _point.longitude != 0
                    ? _address
                    : l10n.placesPickOnMap,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.adminOfferActive),
              value: _active,
              onChanged: (value) => setState(() => _active = value),
            ),
            AppSectionHeader(title: l10n.placeEditorPage),
            PlacePageFields(
              descriptionEn: _descriptionEn,
              descriptionAr: _descriptionAr,
              opensAt: _opensAt,
              closesAt: _closesAt,
              rating: _rating,
              priceForTwo: _priceForTwo,
              discount: _discount,
            ),
            const SizedBox(height: 12),
            PlaceAmenitiesField(
              selected: _amenities,
              onChanged: (keys) => setState(() => _amenities = keys),
            ),
            AppSectionHeader(title: l10n.placeEditorPictures),
            for (final (String label, String url, String slot) in [
              (l10n.placeLogo, _logoUrl, 'logo'),
              (l10n.placeCover, _coverUrl, 'cover'),
            ]) ...[
              Text(label),
              const SizedBox(height: 6),
              OfferPictureField(
                imageUrl: url,
                isUploading: _uploading == slot,
                onPicked: (picked) => _upload(
                  slot,
                  picked,
                  (u) => slot == 'logo' ? _logoUrl = u : _coverUrl = u,
                ),
              ),
              const SizedBox(height: 12),
            ],
            PlacePictureListField(
              title: l10n.placeMenuImages,
              images: _menuImages,
              isUploading: _uploading == 'menu',
              canAdd: free && _menuImages.length < most,
              onPicked: (picked) => _upload(
                'menu',
                picked,
                (u) => _menuImages = [..._menuImages, u],
              ),
              onRemove: (i) =>
                  setState(() => _menuImages = [..._menuImages]..removeAt(i)),
            ),
            const SizedBox(height: 12),
            PlacePictureListField(
              title: l10n.placeGalleryImages,
              images: _galleryImages,
              isUploading: _uploading == 'gallery',
              canAdd: free && _galleryImages.length < most,
              onPicked: (picked) => _upload(
                'gallery',
                picked,
                (u) => _galleryImages = [..._galleryImages, u],
              ),
              onRemove: (i) => setState(
                () => _galleryImages = [..._galleryImages]..removeAt(i),
              ),
            ),
            const SizedBox(height: 20),
            AppButton(
              label: l10n.adminSave,
              isLoading: _saving,
              onPressed: free ? _save : null,
            ),
          ],
        ),
      ),
    );
  }
}
