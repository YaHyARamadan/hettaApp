import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_page_header.dart';
import 'package:hetta/features/cart/presentation/widgets/cart_icon_button.dart';
import 'package:material_ui/material_ui.dart';

/// The categories tab's top line: the mark and title, search and the cart.
class CategoriesHeader extends StatelessWidget {
  const CategoriesHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppPageHeader(
      title: l10n.categoriesTitle,
      actions: [
        IconButton(
          tooltip: l10n.homeSearchHint,
          onPressed: () => context.pushNamed(RouteNames.search),
          icon: Icon(AppIcons.search, color: AppColors.onSurface),
        ),
        const CartIconButton(),
      ],
    );
  }
}
