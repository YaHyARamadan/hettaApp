import 'package:hetta/core/widgets/app_swipe_to_delete.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/address_card.dart';
import 'package:material_ui/material_ui.dart';

class AddressList extends StatelessWidget {
  const AddressList({
    super.key,
    required this.addresses,
    required this.onAddressTap,
    required this.confirmDelete,
    required this.onAddressDelete,
  });

  final List<Address> addresses;
  final ValueChanged<Address> onAddressTap;

  /// Asked before a swipe deletes an address.
  final Future<bool> Function(Address address) confirmDelete;
  final ValueChanged<Address> onAddressDelete;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (int index = 0; index < addresses.length; index++) ...[
        if (index > 0) const SizedBox(height: 12),
        AppSwipeToDelete(
          itemKey: ValueKey('address-${addresses[index].id}'),
          borderRadius: 24,
          confirm: () => confirmDelete(addresses[index]),
          onDelete: () => onAddressDelete(addresses[index]),
          child: AddressCard(
            address: addresses[index],
            onTap: () => onAddressTap(addresses[index]),
          ),
        ),
      ],
    ],
  );
}
