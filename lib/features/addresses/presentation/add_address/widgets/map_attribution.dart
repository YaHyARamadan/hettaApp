import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_map_tiles.dart';
import 'package:material_ui/material_ui.dart';

/// OpenStreetMap's required credit for its map tiles and data.
class MapAttribution extends StatelessWidget {
  const MapAttribution({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xB3FFFFFF),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Text(
        AppMapTiles.attribution,
        style: AppTextStyles.caption.copyWith(fontSize: 10),
      ),
    ),
  );
}
