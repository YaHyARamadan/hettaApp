import 'package:hetta/features/cart/presentation/widgets/cart_icon_button.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_location_chip.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_notifications_button.dart';
import 'package:material_ui/material_ui.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.content, required this.loading});

  final HomeContent? content;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String city = content?.deliveryCity ?? l10n.homeLocationLabel;
    final bool unread = content?.hasUnreadNotifications ?? false;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 10,
        16,
        4,
      ),
      child: Row(
        children: [
          const HettaLogo(width: 40, height: 40, excludeFromSemantics: true),
          // The name only shows where the phone is wide enough for it.
          if (MediaQuery.sizeOf(context).width >= 400) ...[
            const SizedBox(width: 6),
            Text(
              l10n.appName,
              style: AppTextStyles.title.copyWith(
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: HomeLocationChip(city: city),
            ),
          ),
          const CartIconButton(),
          HomeNotificationsButton(unread: unread),
        ],
      ),
    );
  }
}
