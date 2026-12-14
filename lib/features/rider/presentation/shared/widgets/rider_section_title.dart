import 'package:hetta/core/theme/app_role_style.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// A section title on the rider's dark pages.
class RiderSectionTitle extends StatelessWidget {
  const RiderSectionTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
    child: Semantics(
      header: true,
      child: Text(
        title,
        style: AppTextStyles.title.copyWith(
          fontWeight: FontWeight.w700,
          color: AppRoleStyle.of(context).contentForeground,
        ),
      ),
    ),
  );
}
