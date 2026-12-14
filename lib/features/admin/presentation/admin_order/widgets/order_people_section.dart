import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';
import 'package:hetta/features/admin/domain/entities/order_person.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_file_section.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_icon_line.dart';
import 'package:hetta/features/admin/presentation/admin_order/widgets/order_person_row.dart';
import 'package:material_ui/material_ui.dart';

/// The customer and the rider, with the rider's rating overall and on
/// this order.
class OrderPeopleSection extends StatelessWidget {
  const OrderPeopleSection({super.key, required this.file});

  final OrderFile file;

  List<String> _riderStars(AppLocalizations l10n, OrderPerson rider) => [
    if (rider.averageRating case final double average)
      l10n.adminOrderRiderRating(rider.ratings, average.toStringAsFixed(1))
    else
      l10n.adminOrderNoRatings,
    if (file.rating case final int stars) l10n.adminOrderThisRating(stars),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrderPerson? rider = file.rider;
    return OrderFileSection(
      icon: AppIcons.person,
      title: l10n.adminOrderPeople,
      child: Column(
        children: [
          OrderPersonRow(
            icon: AppIcons.person,
            role: l10n.adminOrderCustomer,
            person: file.customer,
          ),
          const Divider(height: 20),
          if (rider == null)
            OrderIconLine(
              icon: AppIcons.delivery,
              text: l10n.adminOrderNoRider,
              muted: true,
            )
          else
            OrderPersonRow(
              icon: AppIcons.delivery,
              role: l10n.adminOrderRider,
              person: rider,
              extra: _riderStars(l10n, rider),
            ),
        ],
      ),
    );
  }
}
