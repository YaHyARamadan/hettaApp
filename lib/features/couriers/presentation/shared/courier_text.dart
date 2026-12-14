import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/domain/usecases/couriers_usecases.dart';
import 'package:material_ui/material_ui.dart';

/// Names and icons of the ways riders move, their papers and the answers,
/// for the applicant and the admin.
abstract final class CourierText {
  static String vehicle(AppLocalizations l10n, CourierVehicle vehicle) =>
      switch (vehicle) {
        CourierVehicle.walking => l10n.courierWalking,
        CourierVehicle.bicycle => l10n.courierBicycle,
        CourierVehicle.motorcycle => l10n.courierMotorcycle,
        CourierVehicle.car => l10n.courierCar,
      };

  static IconData vehicleIcon(CourierVehicle vehicle) => switch (vehicle) {
    CourierVehicle.walking => AppIcons.walking,
    CourierVehicle.bicycle => AppIcons.bicycle,
    CourierVehicle.motorcycle => AppIcons.motorcycle,
    CourierVehicle.car => AppIcons.car,
  };

  static String paper(AppLocalizations l10n, CourierPaper paper) =>
      switch (paper) {
        CourierPaper.idFront => l10n.courierIdFront,
        CourierPaper.idBack => l10n.courierIdBack,
        CourierPaper.drivingLicense => l10n.courierDrivingLicense,
        CourierPaper.vehicleLicense => l10n.courierVehicleLicense,
      };

  static IconData paperIcon(CourierPaper paper) => switch (paper) {
    CourierPaper.idFront || CourierPaper.idBack => AppIcons.idCard,
    CourierPaper.drivingLicense ||
    CourierPaper.vehicleLicense => AppIcons.license,
  };

  static String status(AppLocalizations l10n, CourierApplicationStatus s) =>
      switch (s) {
        CourierApplicationStatus.pending => l10n.courierStatusPending,
        CourierApplicationStatus.approved => l10n.courierStatusApproved,
        CourierApplicationStatus.rejected => l10n.courierStatusRejected,
      };

  static String problem(AppLocalizations l10n, CourierFormProblem problem) =>
      switch (problem) {
        CourierFormProblem.vehicle => l10n.courierProblemVehicle,
        CourierFormProblem.name => l10n.courierProblemName,
        CourierFormProblem.phone => l10n.courierProblemPhone,
        CourierFormProblem.address => l10n.courierProblemAddress,
        CourierFormProblem.city => l10n.courierProblemCity,
        CourierFormProblem.age => l10n.courierProblemAge,
        CourierFormProblem.papers => l10n.courierProblemPapers,
      };
}
