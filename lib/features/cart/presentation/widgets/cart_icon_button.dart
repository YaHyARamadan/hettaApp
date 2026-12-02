import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_state.dart';
import 'package:material_ui/material_ui.dart';

/// A cart icon with the item count, which bounces when the count changes.
/// Opens the cart.
class CartIconButton extends StatelessWidget {
  const CartIconButton({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<CartCubit, CartState>(
    buildWhen: (previous, current) => previous.itemCount != current.itemCount,
    builder: (BuildContext context, CartState state) => IconButton(
      tooltip: AppLocalizations.of(context).cartViewCart,
      onPressed: () => context.pushNamed(RouteNames.cart),
      icon: Badge(
        isLabelVisible: state.itemCount > 0,
        backgroundColor: AppColors.error,
        label: TweenAnimationBuilder<double>(
          key: ValueKey<int>(state.itemCount),
          tween: Tween(begin: 1.4, end: 1),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutBack,
          builder: (_, double scale, Widget? child) =>
              Transform.scale(scale: scale, child: child),
          child: Text(
            '${state.itemCount}',
            style: AppTextStyles.caption.copyWith(color: AppColors.onError),
          ),
        ),
        child: const Icon(AppIcons.cart, color: AppColors.onSurface),
      ),
    ),
  );
}
