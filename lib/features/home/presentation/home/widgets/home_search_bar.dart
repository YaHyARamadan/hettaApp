import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/widgets/app_search_field.dart';
import 'package:material_ui/material_ui.dart';

class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    child: AppSearchField(
      hint: AppLocalizations.of(context).homeSearchHint,
      readOnly: true,
      onTap: () => context.pushNamed(RouteNames.search),
    ),
  );
}
