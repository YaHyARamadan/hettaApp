import 'package:hetta/core/theme/app_motion.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/core/widgets/app_image_placeholder.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.source,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String source;

  /// How a product picture sits in its frame: the cutouts bundled with the
  /// app show whole, real photos fill the frame.
  static BoxFit pictureFit(String source) =>
      source.startsWith('assets/') ? BoxFit.contain : BoxFit.cover;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final Widget image = source.startsWith('assets/')
        ? Image.asset(
            source,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, _, _) =>
                AppImagePlaceholder(width: width, height: height),
          )
        : source.isEmpty
        ? AppImagePlaceholder(width: width, height: height)
        : CachedNetworkImage(
            imageUrl: source,
            width: width,
            height: height,
            fit: fit,
            memCacheWidth: width == null
                ? null
                : (width! * MediaQuery.devicePixelRatioOf(context)).round(),
            fadeInDuration: AppMotion.medium,
            fadeInCurve: AppMotion.emphasized,
            placeholder: (_, _) => SkeletonBox(
              width: width,
              height: height,
              borderRadius: BorderRadius.zero,
            ),
            errorWidget: (_, _, _) =>
                AppImagePlaceholder(width: width, height: height),
          );

    return borderRadius == null
        ? image
        : ClipRRect(borderRadius: borderRadius!, child: image);
  }
}
