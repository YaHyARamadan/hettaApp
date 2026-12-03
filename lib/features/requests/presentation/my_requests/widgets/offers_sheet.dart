import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/presentation/my_requests/cubit/my_requests_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The riders' prices for a request; accepting one makes it an order.
class OffersSheet extends StatelessWidget {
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

  Future<void> _accept(BuildContext context, RequestOffer offer) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final GoRouter router = GoRouter.of(context);
    final result = await context.read<MyRequestsCubit>().accept(offer.id);
    if (!context.mounted) return;
    result.fold(
      (failure) => AppSnackBar.error(context, failureMessage(l10n, failure)),
      (orderId) {
        Navigator.of(context).pop();
        router.pushNamed(
          RouteNames.orderTracking,
          pathParameters: {'orderId': orderId},
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return FutureBuilder<Either<Failure, List<RequestOffer>>>(
      future: context.read<MyRequestsCubit>().offers(request.id),
      builder: (context, snapshot) {
        final List<RequestOffer> offers =
            snapshot.data?.getOrElse((_) => const []) ?? const [];
        return Padding(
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
                  Card(
                    child: ListTile(
                      title: Text(
                        '${offer.riderName} · '
                        '${Formatters.formatPiasters(offer.totalInPiasters, lang)}',
                      ),
                      subtitle: Text(
                        [
                          l10n.requestOfferBreakdown(
                            Formatters.formatPiasters(
                              offer.itemsInPiasters,
                              lang,
                            ),
                            Formatters.formatPiasters(
                              offer.deliveryInPiasters,
                              lang,
                            ),
                          ),
                          if (offer.note.isNotEmpty) offer.note,
                        ].join('\n'),
                      ),
                      trailing: FilledButton(
                        onPressed: () => _accept(context, offer),
                        child: Text(l10n.trackingExtraFeeAccept),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}
