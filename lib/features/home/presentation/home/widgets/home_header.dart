import 'package:hetta/features/cart/cart.dart';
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const HettaLogo(
                width: 58,
                height: 48,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 6),
              Text(
                l10n.appName,
                style: AppTextStyles.title.copyWith(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HomeLocationChip(city: city),
              const CartIconButton(),
              HomeNotificationsButton(unread: unread),
            ],
          ),
        ],
      ),
    );
  }
}
