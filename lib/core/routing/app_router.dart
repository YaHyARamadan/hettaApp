import 'package:go_router/go_router.dart';
import 'package:hatta/core/l10n/app_localizations.dart';
import 'package:hatta/core/routing/route_names.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the app's router. Feature routes get their own [GoRoute]s here as
/// features are built.
GoRouter createAppRouter() => GoRouter(
  initialLocation: _homePath,
  // TODO(auth): add a top-level redirect here once the auth state exists.
  routes: [
    // TODO(home): point this route at the home feature's screen.
    GoRoute(
      path: _homePath,
      name: RouteNames.home,
      builder: (context, state) => const _HomePlaceholder(),
    ),
  ],
);

const String _homePath = '/';

/// Stands in for the home screen until the home feature exists.
class _HomePlaceholder extends StatelessWidget {
  const _HomePlaceholder();

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text(AppLocalizations.of(context).appName)));
}
