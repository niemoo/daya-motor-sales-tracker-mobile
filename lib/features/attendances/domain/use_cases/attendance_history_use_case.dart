import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/attendances/domain/entities/attendance_history_entity.dart';
import 'package:mobile/features/attendances/domain/repositories/attendance_repository.dart';

class AttendanceHistoryUseCase {
  final AttendanceRepository _repository;

  AttendanceHistoryUseCase(this._repository);

  ResultFuture<AttendanceHistoryEntity> call(String date) {
    return _repository.getDailyHistory(date);
  }
}
