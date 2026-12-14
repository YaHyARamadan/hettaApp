import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// The receipt the rider bought a private order with.
class OrderReceiptCard extends StatelessWidget {
  const OrderReceiptCard({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: AppLocalizations.of(context).orderReceipt),
        AppNetworkImage(
          source: url,
          height: 220,
          fit: BoxFit.cover,
          borderRadius: BorderRadius.circular(16),
        ),
      ],
    ),
  );
}
