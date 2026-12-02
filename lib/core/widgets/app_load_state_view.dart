import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/widgets/app_error_view.dart';
import 'package:material_ui/material_ui.dart';

/// Renders a [LoadState]: [loading] (a skeleton) while loading, the error
/// view with retry on failure, [empty] when [isEmpty] says the data is empty,
/// and [builder] otherwise.
class AppLoadStateView<T> extends StatelessWidget {
  const AppLoadStateView({
    super.key,
    required this.state,
    required this.loading,
    required this.onRetry,
    required this.builder,
    this.isEmpty,
    this.empty,
  });

  final LoadState<T> state;
  final Widget loading;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;
  final bool Function(T data)? isEmpty;
  final Widget? empty;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return switch (state) {
      Loading<T>() => loading,
      LoadFailed<T>(:final failure) => AppErrorView(
        message: failureMessage(l10n, failure),
        retryLabel: l10n.homeRetry,
        onRetry: onRetry,
      ),
      Loaded<T>(:final data)
          when empty != null && (isEmpty?.call(data) ?? false) =>
        empty!,
      Loaded<T>(:final data) => builder(data),
    };
  }
}
