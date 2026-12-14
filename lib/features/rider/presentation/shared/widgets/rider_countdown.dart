import 'dart:async';

import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Minutes and seconds left until [until], ticking every second; 0:00
/// once it passed.
class RiderCountdown extends StatefulWidget {
  const RiderCountdown({super.key, required this.until, this.style});

  final DateTime until;
  final TextStyle? style;

  static String format(Duration left) {
    final Duration clamped = left.isNegative ? Duration.zero : left;
    final int minutes = clamped.inMinutes;
    final int seconds = clamped.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  State<RiderCountdown> createState() => _RiderCountdownState();
}

class _RiderCountdownState extends State<RiderCountdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      RiderCountdown.format(widget.until.difference(DateTime.now())),
      style: (widget.style ?? AppTextStyles.body).copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
