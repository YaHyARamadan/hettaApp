import 'package:hetta/features/reports/presentation/reports/widgets/new_report_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the new report sheet once, right after the page shows, when the
/// customer came here to report a problem (from an order or the checkout).
class NewReportLauncher extends StatefulWidget {
  const NewReportLauncher({super.key, this.orderId});

  final String? orderId;

  @override
  State<NewReportLauncher> createState() => _NewReportLauncherState();
}

class _NewReportLauncherState extends State<NewReportLauncher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) NewReportSheet.show(context, orderId: widget.orderId);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
