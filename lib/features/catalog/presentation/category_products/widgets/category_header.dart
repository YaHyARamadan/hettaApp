import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/features/cart/presentation/widgets/cart_icon_button.dart';
import 'package:material_ui/material_ui.dart';

/// A category opened from home: back, the title, search and the cart.
class CategoryHeader extends StatelessWidget {
  const CategoryHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => AppBackHeader(
    title: title,
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: AppLocalizations.of(context).homeSearchHint,
          onPressed: () => context.pushNamed(RouteNames.search),
          icon: Icon(AppIcons.search, color: AppColors.onSurface),
        ),
        const CartIconButton(),
      ],
    ),
  );
}
