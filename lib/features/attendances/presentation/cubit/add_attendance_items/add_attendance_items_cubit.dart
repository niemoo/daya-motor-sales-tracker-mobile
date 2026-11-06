import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/attendances/domain/entities/add_attendance_items_request_entity.dart';
import 'package:mobile/features/attendances/domain/use_cases/add_attendance_items_use_case.dart';
import 'package:mobile/features/attendances/presentation/cubit/add_attendance_items/add_attendance_items_state.dart';

class AddAttendanceItemsCubit extends Cubit<AddAttendanceItemsState> {
  final AddAttendanceItemsUseCase _useCase;

  AddAttendanceItemsCubit(this._useCase)
    : super(const AddAttendanceItemsInitial());

  Future<void> addAttendanceItems({
    required int attendanceId,
    required List<AddAttendanceItemsRequestEntity> items,
  }) async {
    emit(const AddAttendanceItemsLoading());

    final result = await _useCase(
      AddAttendanceItemsParams(attendanceId: attendanceId, items: items),
    );

    result.fold(
      (failure) => emit(AddAttendanceItemsFailure(failure.message)),
      (data) => emit(AddAttendanceItemsSuccess(data)),
    );
  }
}
