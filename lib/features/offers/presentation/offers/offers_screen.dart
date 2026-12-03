import 'package:hetta/features/offers/presentation/offers/widgets/offers_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/offers/presentation/offers/cubit/offers_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The current offers.
class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocProvider<OffersCubit>(
      create: (_) => getIt<OffersCubit>(param1: lang)..load(),
      child: const OffersView(),
    );
  }
}
