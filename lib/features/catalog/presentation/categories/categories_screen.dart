import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/catalog/presentation/categories/cubit/categories_cubit.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/categories_view.dart';
import 'package:material_ui/material_ui.dart';

/// The categories tab: every category, the offers, and each category's
/// products behind tabs.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocProvider<CategoriesCubit>(
      create: (_) => getIt<CategoriesCubit>(param1: lang)..load(),
      child: const CategoriesView(),
    );
  }
}
