import 'package:hetta/features/checkout/presentation/checkout/widgets/checkout_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/checkout/presentation/checkout/cubit/checkout_cubit.dart';
import 'package:material_ui/material_ui.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocProvider<CheckoutCubit>(
      create: (_) => getIt<CheckoutCubit>()..load(lang),
      child: const CheckoutView(),
    );
  }
}
