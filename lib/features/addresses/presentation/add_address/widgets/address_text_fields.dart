import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The street and city the pin points at. They fill in as the map settles
/// and the user can correct them.
class AddressTextFields extends StatefulWidget {
  const AddressTextFields({
    super.key,
    required this.street,
    required this.city,
    required this.onStreet,
    required this.onCity,
  });

  final String street;
  final String city;
  final ValueChanged<String> onStreet;
  final ValueChanged<String> onCity;

  @override
  State<AddressTextFields> createState() => _AddressTextFieldsState();
}

class _AddressTextFieldsState extends State<AddressTextFields> {
  late final TextEditingController _street = TextEditingController(
    text: widget.street,
  );
  late final TextEditingController _city = TextEditingController(
    text: widget.city,
  );

  @override
  void didUpdateWidget(AddressTextFields old) {
    super.didUpdateWidget(old);
    // Take the looked-up address, without fighting the user's own typing.
    if (widget.street != _street.text && widget.street != old.street) {
      _street.text = widget.street;
    }
    if (widget.city != _city.text && widget.city != old.city) {
      _city.text = widget.city;
    }
  }

  @override
  void dispose() {
    _street.dispose();
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        TextField(
          controller: _street,
          onChanged: widget.onStreet,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(hintText: l10n.addAddressStreet),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _city,
          onChanged: widget.onCity,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(hintText: l10n.addAddressCity),
        ),
      ],
    );
  }
}
