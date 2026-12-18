import 'package:hetta/features/payment/presentation/payment/widgets/payment_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/payment/presentation/payment/cubit/payment_cubit.dart';
import 'package:material_ui/material_ui.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key, this.cubit});

  final PaymentCubit? cubit;

  @override
  Widget build(BuildContext context) => BlocProvider<PaymentCubit>(
    create: (_) => (cubit ?? PaymentCubit())..load(),
    child: const PaymentView(),
  );
}
