import 'package:hetta/features/payment/presentation/payment/widgets/payment_method_list.dart';
import 'package:hetta/features/payment/presentation/payment/widgets/payment_transfer_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/features/checkout/presentation/checkout/cubit/checkout_cubit.dart';
import 'package:hetta/features/checkout/presentation/checkout/cubit/checkout_state.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/address_picker_sheet.dart';
import 'package:hetta/features/checkout/presentation/checkout/widgets/credit_toggle_card.dart';
import 'package:hetta/features/checkout/presentation/checkout/widgets/delivery_address_card.dart';
import 'package:hetta/features/checkout/presentation/checkout/widgets/delivery_time_card.dart';
import 'package:hetta/features/checkout/presentation/checkout/widgets/order_summary_card.dart';
import 'package:hetta/features/checkout/presentation/checkout/widgets/pickup_place_card.dart';
import 'package:hetta/core/widgets/app_support_link.dart';
import 'package:material_ui/material_ui.dart';

/// Address, delivery time, payment method and the order summary.
class CheckoutForm extends StatelessWidget {
  const CheckoutForm({super.key, required this.state});

  final CheckoutReady state;

  /// Opens the map to add an address; the new one is selected on return.
  Future<void> _addAddress(BuildContext context) async {
    final CheckoutCubit cubit = context.read<CheckoutCubit>();
    final String languageCode = Localizations.localeOf(context).languageCode;
    final Object? added = await context.pushNamed(RouteNames.addAddress);
    if (added is String) {
      await cubit.reloadAddresses(languageCode, selectId: added);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CheckoutCubit cubit = context.read<CheckoutCubit>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        DeliveryAddressCard(
          address: state.selectedAddress,
          onChange: () => state.addresses.isEmpty
              ? _addAddress(context)
              : AddressPickerSheet.show(
                  context,
                  addresses: state.addresses,
                  selectedId: state.selectedAddressId,
                  onSelected: (address) => cubit.selectAddress(address.id),
                  onAdd: () => _addAddress(context),
                ),
        ),
        const SizedBox(height: 12),
        PickupPlaceCard(pickup: state.pickup, onChanged: cubit.setPickup),
        const SizedBox(height: 12),
        const DeliveryTimeCard(),
        const SizedBox(height: 16),
        AppSectionHeader(title: l10n.checkoutPaymentMethod),
        PaymentMethodList(
          methods: state.methods,
          selectedMethodId: state.selectedMethodId,
          onSelect: cubit.selectMethod,
        ),
        if (state.selectedMethod case final method? when method.needsTransfer)
          PaymentTransferCard(
            key: ValueKey(method.id),
            method: method,
            reference: state.paymentReference,
            onReferenceChanged: cubit.setPaymentReference,
          ),
        CreditToggleCard(useCredit: state.useCredit),
        const SizedBox(height: 16),
        const OrderSummaryCard(),
        const SizedBox(height: 12),
        const AppSupportLink(),
      ],
    );
  }
}
