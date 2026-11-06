import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/attendances/domain/use_cases/attendance_items_use_case.dart';
import 'package:mobile/features/attendances/presentation/cubit/attendance_items/attendance_items_state.dart';

class AttendanceItemsCubit extends Cubit<AttendanceItemsState> {
  final AttendanceItemsUseCase _useCase;

  AttendanceItemsCubit(this._useCase) : super(const AttendanceItemsInitial());

  Future<void> getAttendanceItems({required int attendanceId}) async {
    emit(const AttendanceItemsLoading());

    final result = await _useCase(attendanceId);

    result.fold(
      (failure) => emit(AttendanceItemsFailure(failure.message)),
      (data) => emit(AttendanceItemsSuccess(data)),
    );
  }
}
