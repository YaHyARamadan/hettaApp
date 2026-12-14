import 'dart:async';

import 'package:hetta/core/widgets/app_ambient_motion.dart';
import 'package:hetta/features/home/presentation/home/widgets/offers_carousel.dart';
import 'package:hetta/features/notifications/notifications.dart';

/// Runs before every test file: the endless background drift is turned off
/// so `pumpAndSettle` can settle, and live alerts (realtime and a native
/// plugin) stay off.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  AppAmbientMotion.enabled = false;
  OffersCarousel.autoPlay = false;
  LiveAlertsListener.enabled = false;
  await testMain();
}
