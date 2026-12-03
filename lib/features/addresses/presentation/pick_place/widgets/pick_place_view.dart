import 'package:flutter/services.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/address_map.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/location_problem_banner.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/locate_me_button.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/map_attribution.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/map_top_bar.dart';
import 'package:hetta/features/addresses/presentation/pick_place/widgets/pick_place_panel.dart';
import 'package:material_ui/material_ui.dart';

class PickPlaceView extends StatelessWidget {
  const PickPlaceView({super.key});

  @override
  Widget build(BuildContext context) => const AnnotatedRegion(
    value: SystemUiOverlayStyle.dark,
    child: Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(child: AddressMap()),
          SafeArea(
            child: Column(
              children: [
                MapTopBar(),
                LocationProblemBanner(),
                Spacer(),
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: 8,
                    end: 16,
                    bottom: 12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [MapAttribution(), Spacer(), LocateMeButton()],
                  ),
                ),
                PickPlacePanel(),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
