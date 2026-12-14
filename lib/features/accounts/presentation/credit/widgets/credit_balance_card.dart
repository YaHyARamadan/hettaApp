import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/accounts/presentation/credit/cubit/credit_cubit.dart';
import 'package:hetta/features/accounts/presentation/credit/widgets/credit_balance_content.dart';
import 'package:material_ui/material_ui.dart';

/// The customer's Hetta credit (refunds and cashback the admin granted),
/// shown only when there is some. It pays a next order at checkout.
class CreditBalanceCard extends StatelessWidget {
  const CreditBalanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<CreditCubit>()) return const SizedBox.shrink();
    return BlocProvider(
      create: (_) => getIt<CreditCubit>()..load(),
      child: BlocBuilder<CreditCubit, LoadState<int>>(
        builder: (context, state) => switch (state) {
          Loaded<int>(:final data) when data > 0 => Padding(
            padding: const EdgeInsets.only(top: 12),
            child: CreditBalanceContent(creditInPiasters: data),
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}
