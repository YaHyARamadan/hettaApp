import 'package:flutter_map/flutter_map.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/rider_live_marker.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's marker layer. When a new position arrives the pin glides
/// there over a couple of seconds instead of jumping.
class RiderGlideLayer extends StatefulWidget {
  const RiderGlideLayer({super.key, required this.point});

  final LatLng point;

  @override
  State<RiderGlideLayer> createState() => _RiderGlideLayerState();
}

class _RiderGlideLayerState extends State<RiderGlideLayer> {
  late LatLng _from = widget.point;

  @override
  void didUpdateWidget(RiderGlideLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.point != widget.point) _from = oldWidget.point;
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    key: ValueKey(widget.point),
    tween: Tween<double>(begin: 0, end: 1),
    duration: const Duration(milliseconds: 2200),
    curve: Curves.easeInOut,
    builder: (context, t, _) => MarkerLayer(
      markers: [
        Marker(
          point: LatLng(
            _from.latitude + (widget.point.latitude - _from.latitude) * t,
            _from.longitude + (widget.point.longitude - _from.longitude) * t,
          ),
          width: 64,
          height: 64,
          child: const RiderLiveMarker(),
        ),
      ],
    ),
  );
}
