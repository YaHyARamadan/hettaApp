import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:material_ui/material_ui.dart';

/// Words and icons for a rider step, shared by the rider's dashboard, the
/// customer's timeline and the order chat.
extension RiderStepText on RiderStep {
  /// What the rider did, as the chat and staff read it.
  String done(AppLocalizations l10n) => switch (this) {
    RiderStep.accepted => l10n.riderStepAccepted,
    RiderStep.atStore => l10n.riderStepAtStore,
    RiderStep.pickedUp => l10n.riderStepPickedUp,
    RiderStep.arrived => l10n.riderStepArrived,
    RiderStep.delivered => l10n.riderStepDelivered,
  };

  /// The button the rider taps to mark this step.
  String action(AppLocalizations l10n) => switch (this) {
    RiderStep.accepted => l10n.riderClaim,
    RiderStep.atStore => l10n.riderMarkAtStore,
    RiderStep.pickedUp => l10n.riderMarkPickedUp,
    RiderStep.arrived => l10n.riderMarkArrived,
    RiderStep.delivered => l10n.riderMarkDelivered,
  };

  /// The step as the customer follows it.
  String forCustomer(AppLocalizations l10n) => switch (this) {
    RiderStep.accepted => l10n.trackRiderAccepted,
    RiderStep.atStore => l10n.trackAtStore,
    RiderStep.pickedUp => l10n.trackPickedUp,
    RiderStep.arrived => l10n.trackArrived,
    RiderStep.delivered => l10n.trackDelivered,
  };

  IconData get icon => switch (this) {
    RiderStep.accepted => AppIcons.delivery,
    RiderStep.atStore => AppIcons.storefront,
    RiderStep.pickedUp => AppIcons.bag,
    RiderStep.arrived => AppIcons.home,
    RiderStep.delivered => AppIcons.check,
  };
}
