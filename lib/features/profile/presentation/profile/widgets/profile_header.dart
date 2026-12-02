import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:hetta/features/cart/presentation/widgets/cart_icon_button.dart';
import 'package:material_ui/material_ui.dart';

/// The logo with the cart, at the top of the tab.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      HettaLogo(width: 62, height: 48, excludeFromSemantics: true),
      Spacer(),
      CartIconButton(),
    ],
  );
}
