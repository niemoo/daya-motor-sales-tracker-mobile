import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/attendances/domain/entities/general_store_lists_entity.dart';
import 'package:mobile/features/attendances/domain/repositories/attendance_repository.dart';

class GeneralStoreListsUseCase {
  final AttendanceRepository _repository;

  GeneralStoreListsUseCase(this._repository);

  ResultFuture<GeneralStoreListsEntity> call(String keyword) =>
      _repository.getGeneralStoreLists(keyword);
}
