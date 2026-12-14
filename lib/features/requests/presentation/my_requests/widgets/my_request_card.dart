import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/presentation/my_requests/cubit/my_requests_cubit.dart';
import 'package:hetta/features/requests/presentation/my_requests/widgets/offers_sheet.dart';
import 'package:hetta/features/requests/presentation/shared/request_tags.dart';
import 'package:material_ui/material_ui.dart';

/// A request: open ones show their offers; accepted ones open the order.
class MyRequestCard extends StatelessWidget {
  const MyRequestCard({super.key, required this.request});

  final CustomRequest request;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool open = request.status == RequestStatus.open;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppSurfaceCard(
        onTap: request.orderId != null
            ? () => context.pushNamed(
                RouteNames.orderDetails,
                pathParameters: {'orderId': request.orderId!},
              )
            : open
            ? () => OffersSheet.show(context, request)
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RequestTags(request: request),
            const SizedBox(height: 8),
            Text(
              request.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              '${request.pickupLabel} · ${Formatters.formatDateTime(request.createdAt)}',
              style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  switch (request.status) {
                    RequestStatus.open => l10n.requestOffers(
                      request.offerCount,
                    ),
                    RequestStatus.accepted => l10n.requestAccepted,
                    RequestStatus.cancelled => l10n.requestCancelled,
                  },
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const Spacer(),
                if (request.orderId case final orderId?) ...[
                  IconButton.filledTonal(
                    tooltip: l10n.chatWithRider,
                    onPressed: () => context.pushNamed(
                      RouteNames.orderChat,
                      pathParameters: {'orderId': orderId},
                    ),
                    icon: const Icon(AppIcons.chat),
                  ),
                  const SizedBox(width: 4),
                  FilledButton.icon(
                    onPressed: () => context.pushNamed(
                      RouteNames.orderDetails,
                      pathParameters: {'orderId': orderId},
                    ),
                    icon: const Icon(AppIcons.delivery, size: 18),
                    label: Text(l10n.requestTrack),
                  ),
                ],
                if (open)
                  TextButton(
                    onPressed: () =>
                        context.read<MyRequestsCubit>().cancel(request.id),
                    child: Text(l10n.requestCancel),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
