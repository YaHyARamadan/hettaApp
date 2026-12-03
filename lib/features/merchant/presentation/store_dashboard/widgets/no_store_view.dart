import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:material_ui/material_ui.dart';

class NoStoreView extends StatelessWidget {
  const NoStoreView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      body: AppGradientBackground(
        child: Column(
          children: [
            AppBackHeader(title: l10n.storeDashboard),
            Expanded(
              child: AppEmptyView(
                icon: AppIcons.storefront,
                message: l10n.storeNone,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
