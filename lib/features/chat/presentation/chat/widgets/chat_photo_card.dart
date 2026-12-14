import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_card_frame.dart';
import 'package:material_ui/material_ui.dart';

/// The photo the rider took of the order at the restaurant. Tap to see it
/// full screen.
class ChatPhotoCard extends StatelessWidget {
  const ChatPhotoCard({super.key, required this.url, required this.sentAt});

  final String url;
  final DateTime sentAt;

  void _open(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      insetPadding: const EdgeInsets.all(12),
      clipBehavior: Clip.antiAlias,
      child: InteractiveViewer(
        child: AppNetworkImage(source: url, fit: BoxFit.contain),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ChatCardFrame(
    icon: AppIcons.camera,
    title: AppLocalizations.of(context).chatPickupPhoto,
    sentAt: sentAt,
    accent: AppColors.success,
    child: GestureDetector(
      onTap: () => _open(context),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: AppNetworkImage(source: url, borderRadius: AppRadii.cardAll),
      ),
    ),
  );
}
