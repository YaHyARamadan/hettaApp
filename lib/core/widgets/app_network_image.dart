import 'package:cached_network_image/cached_network_image.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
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
                _ImagePlaceholder(width: width, height: height),
          )
        : source.isEmpty
        ? _ImagePlaceholder(width: width, height: height)
        : CachedNetworkImage(
            imageUrl: source,
            width: width,
            height: height,
            fit: fit,
            memCacheWidth: width == null
                ? null
                : (width! * MediaQuery.devicePixelRatioOf(context)).round(),
            placeholder: (_, _) =>
                _ImagePlaceholder(width: width, height: height),
            errorWidget: (_, _, _) =>
                _ImagePlaceholder(width: width, height: height),
          );

    return borderRadius == null
        ? image
        : ClipRRect(borderRadius: borderRadius!, child: image);
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({this.width, this.height});

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    color: AppColors.primarySoft.withValues(alpha: 0.35),
    alignment: Alignment.center,
    child: Icon(AppIcons.image, color: AppColors.primaryDeep),
  );
}
