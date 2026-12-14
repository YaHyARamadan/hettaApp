import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// A column of plain text fields, given as (label, controller) pairs.
/// Keeps long forms short: one entry per field instead of a block each.
class AppFieldGroup extends StatelessWidget {
  const AppFieldGroup({
    super.key,
    required this.fields,
    this.keyboardType,
    this.onChanged,
  });

  final List<(String, TextEditingController)> fields;

  /// Applies to every field (numbers, for a group of prices).
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (label, controller) in fields)
          AppTextField(
            label: label,
            hint: '',
            controller: controller,
            keyboardType: keyboardType,
            onChanged: onChanged,
          ),
      ],
    );
  }
}
