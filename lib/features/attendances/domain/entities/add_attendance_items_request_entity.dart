import 'package:equatable/equatable.dart';

class AddAttendanceItemsRequestEntity extends Equatable {
  final String kodePart;
  final int quantity;
  final String? notes;

  const AddAttendanceItemsRequestEntity({
    required this.kodePart,
    required this.quantity,
    this.notes,
  });

  @override
  List<Object?> get props => [kodePart, quantity, notes];
}
