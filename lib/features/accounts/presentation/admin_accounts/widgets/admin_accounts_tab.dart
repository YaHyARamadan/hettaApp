import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/cubit/admin_accounts_cubit.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/widgets/admin_accounts_view.dart';
import 'package:material_ui/material_ui.dart';

/// The admin's accounts section: its cubit lives as long as the tab.
class AdminAccountsTab extends StatelessWidget {
  const AdminAccountsTab({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<AdminAccountsCubit>()..load(),
    child: const AdminAccountsView(),
  );
}
