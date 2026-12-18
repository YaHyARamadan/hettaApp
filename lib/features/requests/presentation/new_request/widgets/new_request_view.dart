import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_bottom_action_bar.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/address_picker_sheet.dart';
import 'package:hetta/features/requests/presentation/new_request/cubit/new_request_cubit.dart';
import 'package:hetta/features/requests/presentation/new_request/cubit/new_request_state.dart';
import 'package:hetta/features/requests/presentation/new_request/widgets/request_delivery_note.dart';
import 'package:hetta/features/requests/presentation/new_request/widgets/request_description_field.dart';
import 'package:hetta/features/requests/presentation/new_request/widgets/request_hero.dart';
import 'package:hetta/features/requests/presentation/new_request/widgets/request_intro_sheet.dart';
import 'package:hetta/features/requests/presentation/new_request/widgets/request_kind_selector.dart';
import 'package:hetta/features/requests/presentation/new_request/widgets/request_payment_selector.dart';
import 'package:hetta/features/requests/presentation/new_request/widgets/request_route_card.dart';
import 'package:hetta/features/requests/presentation/new_request/widgets/request_step_card.dart';
import 'package:hetta/shared/domain/entities/pickup_point.dart';
import 'package:material_ui/material_ui.dart';

/// The errand's kind, what is wanted, from where, to where and how it is
/// paid, as four short sections under one line of intro, like checkout: the
/// delivery is priced by distance and it is placed as an order.
class NewRequestView extends StatefulWidget {
  const NewRequestView({super.key});

  @override
  State<NewRequestView> createState() => _NewRequestViewState();
}

class _NewRequestViewState extends State<NewRequestView> {
  final TextEditingController _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.read<NewRequestCubit>().state.showIntro) {
        _showIntro();
      }
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _showIntro() async {
    final NewRequestCubit cubit = context.read<NewRequestCubit>();
    await RequestIntroSheet.show(context);
    await cubit.introShown();
  }

  Future<void> _pickOnMap() async {
    final NewRequestCubit cubit = context.read<NewRequestCubit>();
    final PickupPoint? picked = await context.pushNamed<PickupPoint>(
      RouteNames.pickPlace,
    );
    if (picked != null) cubit.setPickup(picked);
  }

  /// "Another place": saved as an address first, so pricing and the
  /// rider's map work from it like any other.
  Future<void> _addDropOff() async {
    final NewRequestCubit cubit = context.read<NewRequestCubit>();
    final String languageCode = Localizations.localeOf(context).languageCode;
    final Object? added = await context.pushNamed(RouteNames.addAddress);
    if (added is String) {
      await cubit.reloadAddresses(languageCode, selectId: added);
    }
  }

  void _pickFrom(NewRequestState state) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (state.pickupAddresses.isEmpty) {
      _pickOnMap();
      return;
    }
    AddressPickerSheet.show(
      context,
      title: l10n.requestFromPlaceholder,
      addLabel: l10n.requestPickOnMap,
      addresses: state.pickupAddresses,
      selectedId: state.pickupAddressId,
      onSelected: context.read<NewRequestCubit>().setPickupAddress,
      onAdd: _pickOnMap,
    );
  }

  void _pickTo(NewRequestState state) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (state.addresses.isEmpty) {
      _addDropOff();
      return;
    }
    final NewRequestCubit cubit = context.read<NewRequestCubit>();
    AddressPickerSheet.show(
      context,
      title: l10n.requestToPlaceholder,
      addLabel: l10n.requestOtherPlace,
      addresses: state.addresses,
      selectedId: state.addressId,
      onSelected: (address) => cubit.setAddress(address.id),
      onAdd: _addDropOff,
    );
  }

  void _onChange(BuildContext context, NewRequestState state) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (state.orderId case final String orderId?) {
      // An order like any other: its page follows it live.
      AppSnackBar.success(context, l10n.requestSent);
      context.goNamed(
        RouteNames.orderDetails,
        pathParameters: {'orderId': orderId},
      );
    } else if (state.failure case final Failure failure) {
      AppSnackBar.error(
        context,
        failure is ValidationFailure
            ? l10n.requestInvalid
            : failureMessage(l10n, failure),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final NewRequestCubit cubit = context.read<NewRequestCubit>();
    return BlocConsumer<NewRequestCubit, NewRequestState>(
      listenWhen: (a, b) =>
          (b.sent && !a.sent) || (b.failure != null && a.failure != b.failure),
      listener: _onChange,
      builder: (context, state) => Scaffold(
        backgroundColor: AppColors.page,
        bottomNavigationBar: AppBottomActionBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RequestDeliveryNote(feeInPiasters: state.deliveryFeeInPiasters),
              AppButton(
                label: l10n.requestSend,
                isLoading: state.isSending,
                trailingIcon: AppIcons.arrowForward,
                onPressed: () => cubit.send(_text.text),
              ),
            ],
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              AppBackHeader(title: l10n.requestTitle),
              RequestHero(onHowItWorks: _showIntro),
              RequestStepCard(
                title: l10n.requestKindTitle,
                child: RequestKindSelector(
                  selected: state.kind,
                  onSelected: cubit.setKind,
                ),
              ),
              RequestStepCard(
                title: l10n.requestWhatTitle,
                child: RequestDescriptionField(
                  controller: _text,
                  kind: state.kind,
                ),
              ),
              RequestStepCard(
                title: l10n.requestWhereTitle,
                child: RequestRouteCard(
                  from: state.pickup?.label,
                  to: switch (state.dropAddress) {
                    final address? => '${address.label} · ${address.street}',
                    null => null,
                  },
                  onPickFrom: () => _pickFrom(state),
                  onPickTo: () => _pickTo(state),
                ),
              ),
              RequestStepCard(
                title: l10n.requestPaymentTitle,
                child: RequestPaymentSelector(
                  methods: state.methods,
                  selectedId: state.methodId,
                  onSelected: cubit.setPaymentMethod,
                  note: l10n.requestCashOnly,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
