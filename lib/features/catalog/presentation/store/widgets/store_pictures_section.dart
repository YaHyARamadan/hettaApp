import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/widgets/app_image_viewer.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:material_ui/material_ui.dart';

/// A titled row of pictures (the paper menu, or photos of the place); a tap
/// opens them full screen at that picture.
class StorePicturesSection extends StatelessWidget {
  const StorePicturesSection({
    super.key,
    required this.title,
    required this.images,
    this.titled = true,
    this.tall = false,
  });

  final String title;
  final List<String> images;

  /// Off under the store's tabs, which already name the part.
  final bool titled;

  /// Menu pages are portrait; photos are landscape.
  final bool tall;

  @override
  Widget build(BuildContext context) {
    final double height = tall ? 150 : 110;
    final double width = tall ? 110 : 150;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (titled) AppSectionHeader(title: title),
        SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) => Semantics(
              button: true,
              label: '$title ${index + 1}',
              child: InkWell(
                borderRadius: AppRadii.cardAll,
                onTap: () => AppImageViewer.show(
                  context,
                  images: images,
                  initialIndex: index,
                ),
                child: AppNetworkImage(
                  source: images[index],
                  width: width,
                  height: height,
                  borderRadius: AppRadii.cardAll,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
