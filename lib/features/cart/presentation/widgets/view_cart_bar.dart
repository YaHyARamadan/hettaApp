import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_bottom_action_bar.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_state.dart';
import 'package:hetta/features/cart/presentation/widgets/cart_icon_button.dart';
import 'package:material_ui/material_ui.dart';

/// "2 items · EGP 230 — View cart", shown under product lists while the cart
/// has something in it. Slides away when the cart is empty.
class ViewCartBar extends StatelessWidget {
  const ViewCartBar({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocBuilder<CartCubit, CartState>(
      builder: (BuildContext context, CartState state) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) =>
            SizeTransition(sizeFactor: animation, child: child),
        child: state.isEmpty
            ? const SizedBox.shrink()
            : AppBottomActionBar(
                child: Material(
                  color: AppColors.surfaceCream,
                  shape: const StadiumBorder(),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 4, 4),
                    child: Row(
                      children: [
                        const CartIconButton(),
                        Expanded(
                          child: Text(
                            '${l10n.cartItemsCount(state.itemCount)} • '
                            '${Formatters.formatPiasters(state.summary.subtotalInPiasters, lang)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.onSurface,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: () => context.pushNamed(RouteNames.cart),
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(AppIcons.arrowForward),
                          label: Text(l10n.cartViewCart),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.onSurface,
                            foregroundColor: AppColors.onSecondary,
                            minimumSize: const Size(0, 48),
                            shape: const StadiumBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
