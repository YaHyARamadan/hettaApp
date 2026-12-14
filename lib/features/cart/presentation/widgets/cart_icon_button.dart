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

/// A cart icon with the item count in a small yellow badge.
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
        // Yellow and black, the brand's "you have something here".
        backgroundColor: AppColors.primary,
        textColor: AppColors.onPrimary,
        largeSize: 18,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        offset: const Offset(8, -6),
        textStyle: AppTextStyles.caption.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
        label: Text('${state.itemCount > 99 ? '99+' : state.itemCount}'),
        child: Icon(AppIcons.cart, color: AppColors.onSurface),
      ),
    ),
  );
}
