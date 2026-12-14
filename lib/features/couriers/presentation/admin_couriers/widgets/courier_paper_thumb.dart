import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_image_viewer.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

/// A paper's picture under its name. The bucket is private, so the
/// picture comes through a short-lived link asked for when it shows;
/// tapping opens it full screen.
class CourierPaperThumb extends StatefulWidget {
  const CourierPaperThumb({
    super.key,
    required this.label,
    required this.path,
    required this.link,
  });

  final String label;
  final String path;
  final Future<String?> Function(String path) link;

  @override
  State<CourierPaperThumb> createState() => _CourierPaperThumbState();
}

class _CourierPaperThumbState extends State<CourierPaperThumb> {
  late final Future<String?> _url = widget.link(widget.path);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final BorderRadius radius = BorderRadius.circular(12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1.6,
          child: FutureBuilder<String?>(
            future: _url,
            builder: (context, snapshot) {
              final String? url = snapshot.data;
              if (snapshot.connectionState != ConnectionState.done) {
                return SkeletonBox(borderRadius: radius);
              }
              if (url == null) {
                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCream,
                    borderRadius: radius,
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    l10n.courierPaperFailed,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.ink700,
                    ),
                  ),
                );
              }
              return Semantics(
                button: true,
                label: widget.label,
                child: InkWell(
                  borderRadius: radius,
                  onTap: () => AppImageViewer.show(context, images: [url]),
                  child: ClipRRect(
                    borderRadius: radius,
                    child: AppNetworkImage(source: url),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(AppIcons.idCard, size: 16, color: AppColors.ink500),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(color: AppColors.ink700),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
