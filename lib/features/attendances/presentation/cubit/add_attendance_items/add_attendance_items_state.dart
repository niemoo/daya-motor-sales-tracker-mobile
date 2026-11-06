import 'package:equatable/equatable.dart';
import 'package:mobile/features/attendances/domain/entities/add_attendance_items_entity.dart';

sealed class AddAttendanceItemsState extends Equatable {
  const AddAttendanceItemsState();

  @override
  List<Object?> get props => [];
}

class AddAttendanceItemsInitial extends AddAttendanceItemsState {
  const AddAttendanceItemsInitial();
}

class AddAttendanceItemsLoading extends AddAttendanceItemsState {
  const AddAttendanceItemsLoading();
}

class AddAttendanceItemsSuccess extends AddAttendanceItemsState {
  final AddAttendanceItemsEntity data;

  const AddAttendanceItemsSuccess(this.data);

  @override
  List<Object?> get props => [data];
}

class AddAttendanceItemsFailure extends AddAttendanceItemsState {
  final String message;

  const AddAttendanceItemsFailure(this.message);

  @override
  List<Object?> get props => [message];
}
