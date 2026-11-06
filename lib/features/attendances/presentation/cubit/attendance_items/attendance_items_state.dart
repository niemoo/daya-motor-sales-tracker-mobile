import 'package:equatable/equatable.dart';
import 'package:mobile/features/attendances/domain/entities/attendance_items_entity.dart';

sealed class AttendanceItemsState extends Equatable {
  const AttendanceItemsState();

  @override
  List<Object?> get props => [];
}

class AttendanceItemsInitial extends AttendanceItemsState {
  const AttendanceItemsInitial();
}

class AttendanceItemsLoading extends AttendanceItemsState {
  const AttendanceItemsLoading();
}

class AttendanceItemsSuccess extends AttendanceItemsState {
  final AttendanceItemsEntity data;

  const AttendanceItemsSuccess(this.data);

  @override
  List<Object?> get props => [data];
}

class AttendanceItemsFailure extends AttendanceItemsState {
  final String message;

  const AttendanceItemsFailure(this.message);

  @override
  List<Object?> get props => [message];
}
