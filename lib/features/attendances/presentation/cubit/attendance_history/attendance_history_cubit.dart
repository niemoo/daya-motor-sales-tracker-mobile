import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/attendances/domain/use_cases/attendance_history_use_case.dart';
import 'package:mobile/features/attendances/presentation/cubit/attendance_history/attendance_history_state.dart';

class AttendanceHistoryCubit extends Cubit<AttendanceHistoryState> {
  final AttendanceHistoryUseCase _useCase;

  AttendanceHistoryCubit(this._useCase)
    : super(const AttendanceHistoryInitial());

  Future<void> getDailyHistory({required String date}) async {
    emit(const AttendanceHistoryLoading());

    final result = await _useCase(date);

    result.fold(
      (failure) => emit(AttendanceHistoryFailure(failure.message)),
      (data) => emit(AttendanceHistorySuccess(data)),
    );
  }
}
