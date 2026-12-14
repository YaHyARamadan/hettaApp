import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/features/home/domain/entities/home_voucher.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_voucher_card.dart';
import 'package:material_ui/material_ui.dart';

/// The coupons the admin put on the home page, side by side.
class HomeVouchersStrip extends StatelessWidget {
  const HomeVouchersStrip({super.key, required this.vouchers});

  final List<HomeVoucher> vouchers;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: AppSectionHeader(
          title: AppLocalizations.of(context).homeVouchersTitle,
        ),
      ),
      SizedBox(
        height: HomeVoucherCard.height,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: vouchers.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (BuildContext context, int index) =>
              HomeVoucherCard(voucher: vouchers[index]),
        ),
      ),
    ],
  );
}
