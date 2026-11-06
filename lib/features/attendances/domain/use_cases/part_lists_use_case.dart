import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/attendances/domain/entities/part_lists_entity.dart';
import 'package:mobile/features/attendances/domain/repositories/attendance_repository.dart';

class PartListsUseCase {
  final AttendanceRepository _repository;

  PartListsUseCase(this._repository);

  ResultFuture<PartListsEntity> call(String keyword) =>
      _repository.getPartLists(keyword);
}
