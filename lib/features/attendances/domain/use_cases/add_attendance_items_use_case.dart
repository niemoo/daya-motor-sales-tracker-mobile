import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/attendances/domain/entities/add_attendance_items_entity.dart';
import 'package:mobile/features/attendances/domain/entities/add_attendance_items_request_entity.dart';
import 'package:mobile/features/attendances/domain/repositories/attendance_repository.dart';

class AddAttendanceItemsParams {
  final int attendanceId;
  final List<AddAttendanceItemsRequestEntity> items;

  const AddAttendanceItemsParams({
    required this.attendanceId,
    required this.items,
  });
}

class AddAttendanceItemsUseCase {
  final AttendanceRepository _repository;

  const AddAttendanceItemsUseCase(this._repository);

  ResultFuture<AddAttendanceItemsEntity> call(AddAttendanceItemsParams params) {
    return _repository.addAttendanceItems(
      attendanceId: params.attendanceId,
      items: params.items,
    );
  }
}
