import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hetta/features/addresses/domain/entities/geo_point.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_cubit.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_state.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/map_center_pin.dart';
import 'package:latlong2/latlong.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The map, with the pin fixed at its center. Dragging the map moves the
/// pin's point; the cubit moves the map when it picks the point itself
/// (locate me, a chosen suggestion).
class AddressMap extends StatefulWidget {
  const AddressMap({super.key});

  @override
  State<AddressMap> createState() => _AddressMapState();
}

class _AddressMapState extends State<AddressMap> {
  static const double _zoom = 16;
  // CARTO's Voyager tiles (OpenStreetMap data). The OSM tile servers block
  // app traffic, so they are not used directly.
  static const String _tiles =
      'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png';

  final MapController _controller = MapController();

  @override
  void initState() {
    super.initState();
    // Ask for the device location as soon as the screen opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AddAddressCubit>().locateMe(
        Localizations.localeOf(context).languageCode,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String languageCode = Localizations.localeOf(context).languageCode;
    final GeoPoint start = context.read<AddAddressCubit>().state.point;
    return BlocListener<AddAddressCubit, AddAddressState>(
      listenWhen: (a, b) => a.moveToken != b.moveToken,
      listener: (context, state) => _controller.move(
        LatLng(state.point.latitude, state.point.longitude),
        _zoom,
      ),
      child: Semantics(
        label: AppLocalizations.of(context).addAddressMapLabel,
        child: Stack(
          alignment: Alignment.center,
          children: [
            FlutterMap(
              mapController: _controller,
              options: MapOptions(
                initialCenter: LatLng(start.latitude, start.longitude),
                initialZoom: _zoom,
                minZoom: 4,
                maxZoom: 19,
                onPositionChanged: (camera, hasGesture) {
                  if (!hasGesture) return;
                  context.read<AddAddressCubit>().pinMoved(
                    GeoPoint(camera.center.latitude, camera.center.longitude),
                    languageCode,
                  );
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: _tiles,
                  subdomains: const ['a', 'b', 'c', 'd'],
                  retinaMode: RetinaMode.isHighDensity(context),
                  userAgentPackageName: 'com.hetta.app',
                  // A failed tile must not break the screen.
                  errorTileCallback: (tile, error, stackTrace) {},
                ),
              ],
            ),
            const IgnorePointer(child: MapCenterPin()),
          ],
        ),
      ),
    );
  }
}
