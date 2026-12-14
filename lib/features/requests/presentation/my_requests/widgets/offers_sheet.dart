import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/presentation/my_requests/cubit/my_requests_cubit.dart';
import 'package:hetta/features/requests/presentation/my_requests/widgets/request_offer_card.dart';
import 'package:hetta/features/requests/presentation/my_requests/widgets/transfer_reference_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The riders' prices for a request; accepting one makes it an order.
class OffersSheet extends StatefulWidget {
  const OffersSheet({super.key, required this.request});

  final CustomRequest request;

  static Future<void> show(BuildContext context, CustomRequest request) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => BlocProvider.value(
          value: context.read<MyRequestsCubit>(),
          child: OffersSheet(request: request),
        ),
      );

  @override
  State<OffersSheet> createState() => _OffersSheetState();
}

class _OffersSheetState extends State<OffersSheet> {
  /// Loaded once: rebuilding the sheet must not ask the server again.
  late final Future<Either<Failure, List<RequestOffer>>> _offers = context
      .read<MyRequestsCubit>()
      .offers(widget.request.id);

  /// A request paid by transfer asks for the transfer's reference first;
  /// closing that sheet leaves the offer as it was.
  Future<String?> _transferReference(
    BuildContext context,
    RequestOffer offer,
  ) async {
    final MyRequestsCubit cubit = context.read<MyRequestsCubit>();
    final String methodId = widget.request.paymentMethodId;
    final PaymentMethod method =
        await cubit.paymentMethod(methodId) ??
        PaymentMethod(
          id: methodId,
          type: PaymentMethodType.parse(methodId) ?? PaymentMethodType.cash,
        );
    if (!context.mounted) return null;
    return TransferReferenceSheet.show(
      context,
      method: method,
      totalInPiasters: offer.totalInPiasters,
    );
  }

  Future<void> _accept(BuildContext context, RequestOffer offer) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final GoRouter router = GoRouter.of(context);
    final MyRequestsCubit cubit = context.read<MyRequestsCubit>();
    String? reference;
    if (widget.request.paysByTransfer) {
      reference = await _transferReference(context, offer);
      if (reference == null || !context.mounted) return;
    }
    final result = await cubit.accept(
      widget.request,
      offer.id,
      paymentReference: reference,
    );
    if (!context.mounted) return;
    result.fold(
      (failure) => AppSnackBar.error(
        context,
        failure is ValidationFailure
            ? l10n.requestReferenceNeeded
            : failureMessage(l10n, failure),
      ),
      (orderId) {
        Navigator.of(context).pop();
        router.pushNamed(
          RouteNames.orderDetails,
          pathParameters: {'orderId': orderId},
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return FutureBuilder<Either<Failure, List<RequestOffer>>>(
      future: _offers,
      builder: (context, snapshot) {
        final List<RequestOffer> offers =
            snapshot.data?.getOrElse((_) => const []) ?? const [];
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.requestOffersTitle, style: AppTextStyles.title),
              const SizedBox(height: 8),
              if (!snapshot.hasData)
                const Center(child: CircularProgressIndicator())
              else if (offers.isEmpty)
                Text(l10n.requestNoOffers)
              else
                for (final RequestOffer offer in offers)
                  RequestOfferCard(
                    offer: offer,
                    onAccept: () => _accept(context, offer),
                  ),
            ],
          ),
        );
      },
    );
  }
}
