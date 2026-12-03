import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Swipe a row toward the start edge to delete it. [confirm] runs first and
/// may say no (a dialog, say); the row only leaves when [onDelete] is called.
class AppSwipeToDelete extends StatelessWidget {
  const AppSwipeToDelete({
    super.key,
    required this.itemKey,
    required this.child,
    required this.onDelete,
    this.confirm,
    this.borderRadius = 16,
  });

  final Key itemKey;
  final Widget child;
  final VoidCallback onDelete;
  final Future<bool> Function()? confirm;
  final double borderRadius;

  @override
  Widget build(BuildContext context) => Dismissible(
    key: itemKey,
    direction: DismissDirection.endToStart,
    confirmDismiss: (_) async => confirm == null ? true : await confirm!(),
    onDismissed: (_) => onDelete(),
    background: Container(
      alignment: AlignmentDirectional.centerEnd,
      padding: const EdgeInsetsDirectional.only(end: 24),
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: const Icon(AppIcons.delete, color: AppColors.onSecondary),
    ),
    child: child,
  );
}
