import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';

/// A store the signed-in user works at.
final class MyStore extends Equatable {
  const MyStore({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.isOwner,
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final bool isOwner;

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [id, nameEn, nameAr, isOwner];
}

/// An order to the store, with what to prepare.
final class StoreOrder extends Equatable {
  const StoreOrder({
    required this.id,
    required this.status,
    required this.createdAt,
    required this.totalInPiasters,
    required this.customerName,
    required this.items,
    required this.riderName,
  });

  final String id;
  final OrderStatus status;
  final DateTime createdAt;
  final int totalInPiasters;
  final String customerName;
  final String items;
  final String riderName;

  @override
  List<Object?> get props => [
    id,
    status,
    createdAt,
    totalInPiasters,
    customerName,
    items,
    riderName,
  ];
}

final class StoreMember extends Equatable {
  const StoreMember({
    required this.userId,
    required this.email,
    required this.name,
    required this.phone,
    required this.isOwner,
  });

  final String userId;
  final String email;
  final String name;
  final String phone;
  final bool isOwner;

  @override
  List<Object?> get props => [userId, email, name, phone, isOwner];
}
