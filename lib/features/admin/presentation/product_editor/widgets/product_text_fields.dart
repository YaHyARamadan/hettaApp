import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// The product's names and descriptions in both languages.
class ProductTextFields extends StatelessWidget {
  const ProductTextFields({
    super.key,
    required this.nameEn,
    required this.nameAr,
    required this.descEn,
    required this.descAr,
  });

  final TextEditingController nameEn;
  final TextEditingController nameAr;
  final TextEditingController descEn;
  final TextEditingController descAr;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        AppTextField(label: l10n.adminNameEn, hint: '', controller: nameEn),
        AppTextField(label: l10n.adminNameAr, hint: '', controller: nameAr),
        AppTextField(
          label: l10n.adminDescriptionEn,
          hint: '',
          controller: descEn,
        ),
        AppTextField(
          label: l10n.adminDescriptionAr,
          hint: '',
          controller: descAr,
        ),
      ],
    );
  }
}
