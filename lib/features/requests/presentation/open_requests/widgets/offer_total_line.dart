import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

class OfferTotalLine extends StatelessWidget {
  const OfferTotalLine({
    super.key,
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = (bold ? AppTextStyles.title : AppTextStyles.body)
        .copyWith(
          fontWeight: bold ? FontWeight.w700 : null,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
