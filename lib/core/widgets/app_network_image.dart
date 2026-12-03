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
            placeholder: (_, _) =>
                AppImagePlaceholder(width: width, height: height),
            errorWidget: (_, _, _) =>
                AppImagePlaceholder(width: width, height: height),
          );

    return borderRadius == null
        ? image
        : ClipRRect(borderRadius: borderRadius!, child: image);
  }
}
