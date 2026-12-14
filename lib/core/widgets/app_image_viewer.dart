import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Pictures full screen on black: swipe between them, pinch to zoom.
class AppImageViewer extends StatefulWidget {
  const AppImageViewer({
    super.key,
    required this.images,
    this.initialIndex = 0,
  });

  final List<String> images;
  final int initialIndex;

  static Future<void> show(
    BuildContext context, {
    required List<String> images,
    int initialIndex = 0,
  }) => Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) =>
          AppImageViewer(images: images, initialIndex: initialIndex),
    ),
  );

  @override
  State<AppImageViewer> createState() => _AppImageViewerState();
}

class _AppImageViewerState extends State<AppImageViewer> {
  late final PageController _pages = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.inkSolid,
      appBar: AppBar(
        backgroundColor: AppColors.inkSolid,
        foregroundColor: AppColors.onSecondary,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(AppIcons.close),
        ),
        title: Text(
          l10n.storePictureOf('${_index + 1}', '${widget.images.length}'),
          style: AppTextStyles.body.copyWith(color: AppColors.onSecondary),
        ),
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: widget.images.length,
        onPageChanged: (index) => setState(() => _index = index),
        itemBuilder: (context, index) => InteractiveViewer(
          maxScale: 4,
          child: Center(
            child: AppNetworkImage(
              source: widget.images[index],
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
