import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/presentation/open_requests/cubit/open_requests_cubit.dart';
import 'package:hetta/features/requests/presentation/open_requests/widgets/make_offer_sheet.dart';
import 'package:hetta/features/requests/presentation/shared/request_kind_text.dart';
import 'package:hetta/shared/domain/entities/order_kind.dart';
import 'package:hetta/shared/presentation/payment_method_text.dart';
import 'package:hetta/shared/presentation/widgets/work_card.dart';
import 'package:hetta/shared/presentation/widgets/work_kind_badge.dart';
import 'package:material_ui/material_ui.dart';

/// An "order anything" request on the rider's Home, on the same card as an
/// order: the kind, who asked, from where to where, what they want, and the
/// rider's price (sent or to send).
class OpenRequestCard extends StatelessWidget {
  const OpenRequestCard({super.key, required this.request});

  final CustomRequest request;

  void _price(BuildContext context) => MakeOfferSheet.show(
    context,
    cubit: context.read<OpenRequestsCubit>(),
    request: request,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    String money(int v) => Formatters.formatPiasters(v, lang);
    final int? fee = request.companyDeliveryInPiasters;
    final int? mine = request.myOfferInPiasters;
    final double? km = request.distanceKm;
    return WorkCard(
      badge: WorkKindBadge(kind: OrderKind.parse(request.kind.name)),
      title: RequestKindText.label(l10n, request.kind),
      customerName: request.customerName,
      customerRating: request.customerRating,
      customerRatings: request.customerRatings,
      from: request.pickupLabel,
      to: request.dropLabel.isEmpty ? '—' : request.dropLabel,
      price: fee == null ? '—' : money(fee),
      note: request.description,
      facts: [
        if (km != null)
          (AppIcons.route, l10n.workKmDelivery(km.toStringAsFixed(1))),
        (
          PaymentMethodText.icon(request.paymentMethodId),
          PaymentMethodText.name(l10n, request.paymentMethodId),
        ),
        if (mine != null) (AppIcons.check, l10n.requestMyOffer(money(mine))),
      ],
      onTap: () => _price(context),
      action: AppButton(
        label: mine == null ? l10n.requestMakeOffer : l10n.requestChangeOffer,
        trailingIcon: AppIcons.cash,
        onPressed: () => _price(context),
      ),
    );
  }
}
