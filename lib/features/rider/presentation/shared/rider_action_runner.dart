import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/rider/presentation/shared/rider_failure_text.dart';
import 'package:material_ui/material_ui.dart';

/// Runs a rider action and shows its failure, or opens an outside app and
/// says when it could not.
abstract final class RiderActionRunner {
  /// Returns true when the action worked.
  static Future<bool> run(
    BuildContext context,
    Future<Failure?> Function() action,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Failure? failure = await action();
    if (failure == null) return true;
    if (context.mounted) {
      AppSnackBar.error(context, RiderFailureText.of(l10n, failure));
    }
    return false;
  }

  static Future<void> open(BuildContext context, Future<bool> opening) async {
    final String message = AppLocalizations.of(context).staffCouldNotOpen;
    if (!await opening && context.mounted) {
      AppSnackBar.error(context, message);
    }
  }
}
