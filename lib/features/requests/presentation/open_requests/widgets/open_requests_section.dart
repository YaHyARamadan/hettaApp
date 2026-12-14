import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/requests/presentation/open_requests/cubit/open_requests_cubit.dart';
import 'package:hetta/features/requests/presentation/open_requests/widgets/open_requests_scope_body.dart';
import 'package:material_ui/material_ui.dart';

/// Gives [child] the "order anything" requests the rider can price
/// ([OpenRequestsCubit]), read again now and then and whenever
/// [refreshSignal] changes (pull to refresh). The rider's Home lists them
/// with its orders, in one list.
class OpenRequestsScope extends StatelessWidget {
  const OpenRequestsScope({
    super.key,
    required this.child,
    this.refreshSignal = 0,
  });

  final Widget child;
  final int refreshSignal;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<OpenRequestsCubit>()..load(),
    child: OpenRequestsScopeBody(refreshSignal: refreshSignal, child: child),
  );
}
