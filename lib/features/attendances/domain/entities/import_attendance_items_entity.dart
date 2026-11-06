import 'package:equatable/equatable.dart';

class ImportAttendanceItemsEntity extends Equatable {
  final bool success;
  final String message;
  final ImportAttendanceItemsDataEntity? data;
  final List<String> warnings;

  const ImportAttendanceItemsEntity({
    required this.success,
    required this.message,
    required this.data,
    required this.warnings,
  });

  @override
  List<Object?> get props => [success, message, data, warnings];
}

class ImportAttendanceItemsDataEntity extends Equatable {
  final int attendanceId;
  final String storeName;
  final int totalItems;
  final int totalQty;
  final List<ImportAttendanceItemsDetailsEntity> items;

  const ImportAttendanceItemsDataEntity({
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

class ImportAttendanceItemsDetailsEntity extends Equatable {
  final String kodePart;
  final int quantity;
  final String? notes;

  const ImportAttendanceItemsDetailsEntity({
    required this.kodePart,
    required this.quantity,
    this.notes,
  });

  @override
  List<Object?> get props => [kodePart, quantity, notes];
}
