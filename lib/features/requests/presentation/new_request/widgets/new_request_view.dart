import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_bottom_action_bar.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/requests/presentation/new_request/cubit/new_request_cubit.dart';
import 'package:hetta/features/requests/presentation/new_request/cubit/new_request_state.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';
import 'package:material_ui/material_ui.dart';

/// What you want, where to buy it and where it goes. Riders answer with
/// prices; you pick one.
class NewRequestView extends StatefulWidget {
  const NewRequestView({super.key});

  @override
  State<NewRequestView> createState() => _NewRequestViewState();
}

class _NewRequestViewState extends State<NewRequestView> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickPlace() async {
    final NewRequestCubit cubit = context.read<NewRequestCubit>();
    final PickupPoint? picked = await context.pushNamed<PickupPoint>(
      RouteNames.pickPlace,
    );
    if (picked != null) cubit.setPickup(picked);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<NewRequestCubit, NewRequestState>(
      listenWhen: (a, b) =>
          b.sent || (b.failure != null && a.failure != b.failure),
      listener: (context, state) {
        if (state.sent) {
          AppSnackBar.success(context, l10n.requestSent);
          context.pushReplacementNamed(RouteNames.myRequests);
        } else if (state.failure case final Failure failure) {
          AppSnackBar.error(
            context,
            failure is ValidationFailure
                ? l10n.requestInvalid
                : failureMessage(l10n, failure),
          );
        }
      },
      builder: (context, state) => Scaffold(
        backgroundColor: Colors.transparent,
        bottomNavigationBar: AppBottomActionBar(
          child: AppButton(
            label: l10n.requestSend,
            isLoading: state.isSending,
            trailingIcon: AppIcons.arrowForward,
            onPressed: () => context.read<NewRequestCubit>().send(_text.text),
          ),
        ),
        body: AppGradientBackground(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              AppBackHeader(title: l10n.requestTitle),
              Text(l10n.requestIntro, style: AppTextStyles.body),
              const SizedBox(height: 12),
              AppSurfaceCard(
                child: TextField(
                  controller: _text,
                  minLines: 4,
                  maxLines: 8,
                  maxLength: 1000,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: l10n.requestHint,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AppSurfaceCard(
                onTap: _pickPlace,
                child: Row(
                  children: [
                    const Icon(AppIcons.storefront),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        state.pickup?.label ?? l10n.requestPickPlace,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(AppIcons.chevronForward),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: state.addressId,
                decoration: InputDecoration(labelText: l10n.requestDeliverTo),
                items: [
                  for (final address in state.addresses)
                    DropdownMenuItem(
                      value: address.id,
                      child: Text('${address.label} · ${address.street}'),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    context.read<NewRequestCubit>().setAddress(value);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
