import 'package:equatable/equatable.dart';

class AttendanceItemsEntity extends Equatable {
  final bool success;
  final AttendanceItemsDataEntity data;

  const AttendanceItemsEntity({required this.success, required this.data});

  @override
  List<Object?> get props => [success, data];
}

class AttendanceItemsDataEntity extends Equatable {
  final int attendanceId;
  final String storeName;
  final int totalItems;
  final int totalQty;
  final List<AttendanceItemsDetailsEntity> items;

  const AttendanceItemsDataEntity({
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

class AttendanceItemsDetailsEntity extends Equatable {
  final int id;
  final String kodePart;
  final int quantity;
  final String? notes;

  const AttendanceItemsDetailsEntity({
    required this.id,
    required this.kodePart,
    required this.quantity,
    this.notes,
  });

  @override
  List<Object?> get props => [id, kodePart, quantity, notes];
}
