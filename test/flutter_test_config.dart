import 'dart:async';

import 'package:hetta/core/widgets/app_ambient_motion.dart';

/// Runs before every test file: the endless background drift is turned off
/// so `pumpAndSettle` can settle.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  AppAmbientMotion.enabled = false;
  await testMain();
}
