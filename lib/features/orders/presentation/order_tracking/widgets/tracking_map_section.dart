import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/directions/domain/entities/road_route.dart';
import 'package:hetta/features/orders/domain/entities/tracking_map.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/tracking_route_cubit.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/tracking_map_card.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:material_ui/material_ui.dart';

/// The live map with the road the order takes, like a navigation app: from
/// the rider, through the shop until they picked the order up, to the door.
/// The route follows the rider as the screen re-reads the order.
class TrackingMapSection extends StatefulWidget {
  const TrackingMapSection({super.key, required this.map, this.riderStep});

  final TrackingMap map;
  final RiderStep? riderStep;

  @override
  State<TrackingMapSection> createState() => _TrackingMapSectionState();
}

class _TrackingMapSectionState extends State<TrackingMapSection> {
  late final TrackingRouteCubit _route = getIt<TrackingRouteCubit>();

  List<GeoPoint> get _stops {
    final TrackingMap map = widget.map;
    final RiderStep? step = widget.riderStep;
    final bool beforePickup =
        step == null || step.index < RiderStep.pickedUp.index;
    return [?map.rider, if (beforePickup) ?map.pickup, ?map.destination];
  }

  @override
  void initState() {
    super.initState();
    _route.follow(_stops);
  }

  @override
  void didUpdateWidget(TrackingMapSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.map != widget.map ||
        oldWidget.riderStep != widget.riderStep) {
      _route.follow(_stops);
    }
  }

  @override
  void dispose() {
    _route.close();
    super.dispose();
  }

  Future<void> _openInMaps() async {
    final String message = AppLocalizations.of(context).staffCouldNotOpen;
    final bool opened = await ExternalLinks.route([
      for (final GeoPoint p in _stops) (p.latitude, p.longitude),
    ]);
    if (!opened && mounted) AppSnackBar.error(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<TrackingRouteCubit, RoadRoute?>(
      bloc: _route,
      builder: (context, route) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TrackingMapCard(map: widget.map, route: route),
          if (_stops.length > 1) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _openInMaps,
              icon: const Icon(AppIcons.route),
              label: Text(l10n.trackOpenInMaps),
            ),
          ],
        ],
      ),
    );
  }
}
