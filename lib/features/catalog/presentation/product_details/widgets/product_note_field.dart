import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// A short note for this product ("no onions"), sent with the order.
class ProductNoteField extends StatefulWidget {
  const ProductNoteField({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final String initial;
  final ValueChanged<String> onChanged;

  static const int maxLength = 200;

  @override
  State<ProductNoteField> createState() => _ProductNoteFieldState();
}

class _ProductNoteFieldState extends State<ProductNoteField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    onChanged: widget.onChanged,
    minLines: 1,
    maxLines: 3,
    maxLength: ProductNoteField.maxLength,
    textInputAction: TextInputAction.done,
    decoration: InputDecoration(
      hintText: AppLocalizations.of(context).productNoteHint,
    ),
  );
}
