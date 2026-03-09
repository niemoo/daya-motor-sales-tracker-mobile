import 'package:equatable/equatable.dart';
import 'package:mobile/features/attendances/domain/entities/attendance_history_entity.dart';

sealed class AttendanceHistoryState extends Equatable {
  const AttendanceHistoryState();

  @override
  List<Object?> get props => [];
}

class AttendanceHistoryInitial extends AttendanceHistoryState {
  const AttendanceHistoryInitial();
}

class AttendanceHistoryLoading extends AttendanceHistoryState {
  const AttendanceHistoryLoading();
}

class AttendanceHistorySuccess extends AttendanceHistoryState {
  final AttendanceHistoryEntity message;

  const AttendanceHistorySuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class AttendanceHistoryFailure extends AttendanceHistoryState {
  final String message;

  const AttendanceHistoryFailure(this.message);

  @override
  List<Object?> get props => [message];
}
