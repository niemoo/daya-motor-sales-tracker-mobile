import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/attendances/domain/entities/attendance_items_entity.dart';
import 'package:mobile/features/attendances/domain/repositories/attendance_repository.dart';

class AttendanceItemsUseCase {
  final AttendanceRepository _repository;

  AttendanceItemsUseCase(this._repository);

  ResultFuture<AttendanceItemsEntity> call(int attendanceId) {
    return _repository.getAttendanceItems(attendanceId);
  }
}
