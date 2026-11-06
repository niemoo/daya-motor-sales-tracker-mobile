import 'package:equatable/equatable.dart';

class AddAttendanceItemsEntity extends Equatable {
  final bool success;
  final String message;
  final AddAttendanceItemsDataEntity data;

  const AddAttendanceItemsEntity({
    required this.success,
    required this.message,
    required this.data,
  });

  @override
  List<Object?> get props => [success, message, data];
}

class AddAttendanceItemsDataEntity extends Equatable {
  final int attendanceId;
  final String storeName;
  final int totalItems;
  final int totalQty;
  final List<AddAttendanceItemsDetailsEntity> items;

  const AddAttendanceItemsDataEntity({
    required this.attendanceId,
    required this.storeName,
    required this.totalItems,
    required this.totalQty,
    required this.items,
  });

  @override
  List<Object?> get props => [
    attendanceId,
    storeName,
    totalItems,
    totalQty,
    items,
  ];
}

class AddAttendanceItemsDetailsEntity extends Equatable {
  final String kodePart;
  final int quantity;
  final String? notes;

  const AddAttendanceItemsDetailsEntity({
    required this.kodePart,
    required this.quantity,
    this.notes,
  });

  @override
  List<Object?> get props => [kodePart, quantity, notes];
}
