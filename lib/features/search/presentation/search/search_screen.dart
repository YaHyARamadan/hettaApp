import 'package:hetta/features/search/presentation/search/widgets/search_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/search/presentation/search/cubit/search_cubit.dart';
import 'package:material_ui/material_ui.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.cubit});

  final SearchCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final String languageCode = Localizations.localeOf(context).languageCode;
    return BlocProvider<SearchCubit>(
      create: (_) => (cubit ?? SearchCubit())..start(languageCode),
      child: const SearchView(),
    );
  }
}
