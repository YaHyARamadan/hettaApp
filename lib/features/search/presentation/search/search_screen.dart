import 'package:hetta/features/search/presentation/search/widgets/search_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/search/presentation/search/cubit/search_cubit.dart';
import 'package:material_ui/material_ui.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.cubit});

  /// Injected in tests; the app resolves the cubit from get_it.
  final SearchCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final String languageCode = Localizations.localeOf(context).languageCode;
    return BlocProvider<SearchCubit>(
      create: (_) => (cubit ?? getIt<SearchCubit>())..start(languageCode),
      child: const SearchView(),
    );
  }
}
