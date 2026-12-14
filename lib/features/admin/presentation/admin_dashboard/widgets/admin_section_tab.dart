import 'package:material_ui/material_ui.dart';

/// A section of the admin's dashboard in the pill bar: icon and name.
class AdminSectionTab extends StatelessWidget {
  const AdminSectionTab({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Tab(
    height: 40,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 18), const SizedBox(width: 6), Text(label)],
      ),
    ),
  );
}
