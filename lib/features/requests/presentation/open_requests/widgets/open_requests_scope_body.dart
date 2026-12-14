import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/requests/presentation/open_requests/cubit/open_requests_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Reads the requests again every [refreshEvery] and whenever
/// [refreshSignal] changes.
class OpenRequestsScopeBody extends StatefulWidget {
  const OpenRequestsScopeBody({
    super.key,
    required this.child,
    required this.refreshSignal,
  });

  final Widget child;
  final int refreshSignal;

  static const Duration refreshEvery = Duration(seconds: 20);

  @override
  State<OpenRequestsScopeBody> createState() => _OpenRequestsScopeBodyState();
}

class _OpenRequestsScopeBodyState extends State<OpenRequestsScopeBody> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      OpenRequestsScopeBody.refreshEvery,
      (_) => context.read<OpenRequestsCubit>().load(silent: true),
    );
  }

  @override
  void didUpdateWidget(OpenRequestsScopeBody old) {
    super.didUpdateWidget(old);
    if (old.refreshSignal != widget.refreshSignal) {
      context.read<OpenRequestsCubit>().load(silent: true);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
