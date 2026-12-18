import 'package:hetta/features/cart/presentation/widgets/cart_icon_button.dart';
import 'package:hetta/core/widgets/hetta_brand_mark.dart';
import 'package:material_ui/material_ui.dart';

/// The logo with the cart, at the top of the tab.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) => const Row(
    children: [HettaBrandMark(size: 40), Spacer(), CartIconButton()],
  );
}
