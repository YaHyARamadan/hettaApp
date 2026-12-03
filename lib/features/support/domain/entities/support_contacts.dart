import 'package:equatable/equatable.dart';

/// How customers reach the shop. Each is set in the database
/// (`app_settings`) and left out when empty.
final class SupportContacts extends Equatable {
  const SupportContacts({
    required this.phone,
    required this.whatsApp,
    required this.email,
  });

  final String phone;
  final String whatsApp;
  final String email;

  bool get isEmpty => phone.isEmpty && whatsApp.isEmpty && email.isEmpty;

  @override
  List<Object?> get props => [phone, whatsApp, email];
}
