import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/address_card.dart';
import 'package:material_ui/material_ui.dart';

class AddressList extends StatelessWidget {
  const AddressList({
    super.key,
    required this.addresses,
    required this.onAddressTap,
  });

  final List<Address> addresses;
  final ValueChanged<Address> onAddressTap;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (int index = 0; index < addresses.length; index++) ...[
        if (index > 0) const SizedBox(height: 12),
        AddressCard(
          address: addresses[index],
          onTap: () => onAddressTap(addresses[index]),
        ),
      ],
    ],
  );
}
