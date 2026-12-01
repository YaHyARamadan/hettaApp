import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:material_ui/material_ui.dart';

/// The leading icon of an address card, picked from the address type.
class AddressTypeIcon extends StatelessWidget {
  const AddressTypeIcon({super.key, required this.type});

  final AddressType type;

  IconData get _icon => switch (type) {
    AddressType.home => AppIcons.home,
    AddressType.work => AppIcons.work,
    AddressType.other => AppIcons.location,
  };

  @override
  Widget build(BuildContext context) => AppIconCircle(
    icon: _icon,
    size: 56,
    backgroundColor: AppColors.primarySoft,
  );
}
