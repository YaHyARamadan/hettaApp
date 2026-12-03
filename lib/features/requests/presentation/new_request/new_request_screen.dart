import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/places/places.dart';
import 'package:hetta/features/requests/presentation/new_request/cubit/new_request_cubit.dart';
import 'package:hetta/features/requests/presentation/new_request/widgets/new_request_view.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';
import 'package:material_ui/material_ui.dart';

/// "Order anything": optionally started from a partner place.
class NewRequestScreen extends StatelessWidget {
  const NewRequestScreen({super.key, this.place});

  final PartnerPlace? place;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    final PartnerPlace? from = place;
    return BlocProvider(
      create: (_) => getIt<NewRequestCubit>()
        ..start(
          lang,
          placeId: from?.id,
          pickup: from == null
              ? null
              : PickupPoint(point: from.point, label: from.name(lang)),
        ),
      child: const NewRequestView(),
    );
  }
}
