import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

/// The base map every map in the app draws: OpenStreetMap's tiles. Their
/// policy allows light app use when the app names itself, which
/// [userAgentPackageName] does. Swap the URL here to change the map style
/// everywhere (Google Maps needs an API key and the google_maps package).
class AppMapTiles extends StatelessWidget {
  const AppMapTiles({super.key});

  static const String url = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String attribution = '© OpenStreetMap contributors';

  @override
  Widget build(BuildContext context) => TileLayer(
    urlTemplate: url,
    userAgentPackageName: 'com.hetta.app',
    maxNativeZoom: 19,
    // A failed tile must not break the screen.
    errorTileCallback: (tile, error, stackTrace) {},
  );
}
