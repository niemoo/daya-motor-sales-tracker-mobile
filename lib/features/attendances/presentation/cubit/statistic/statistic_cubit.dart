import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/attendances/domain/use_cases/statistic_use_case.dart';
import 'package:mobile/features/attendances/presentation/cubit/statistic/statistic_state.dart';

class StatisticCubit extends Cubit<StatisticState> {
  final StatisticUseCase _useCase;

  StatisticCubit(this._useCase) : super(const StatisticInitial());

  Future<void> getStatistic({required String date}) async {
    emit(const StatisticLoading());

    final result = await _useCase(date);

    result.fold(
      (failure) => emit(StatisticFailure(failure.message)),
      (data) => emit(StatisticSuccess(data)),
    );
  }
}
