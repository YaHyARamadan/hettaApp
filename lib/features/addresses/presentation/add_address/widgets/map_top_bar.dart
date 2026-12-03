import 'package:go_router/go_router.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/place_search_field.dart';
import 'package:material_ui/material_ui.dart';

/// The round back button and the search field over the top of the map.
class MapTopBar extends StatelessWidget {
  const MapTopBar({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: AppColors.surfaceCream,
          shape: const CircleBorder(),
          elevation: 3,
          child: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => context.canPop() ? context.pop() : context.go('/'),
            icon: const Icon(AppIcons.back, color: AppColors.onSurface),
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(child: PlaceSearchField()),
      ],
    ),
  );
}
