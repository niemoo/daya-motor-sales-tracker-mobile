import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/attendances/domain/entities/statistic_entity.dart';
import 'package:mobile/features/attendances/domain/repositories/attendance_repository.dart';

class StatisticUseCase {
  final AttendanceRepository _repository;

  StatisticUseCase(this._repository);

  ResultFuture<StatisticEntity> call(String date) =>
      _repository.getStatistics(date);
}
