import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/attendances/domain/use_cases/statistic_use_case.dart';
import 'package:mobile/features/attendances/presentation/cubit/statistic_state.dart';

class StatisticCubit extends Cubit<StatisticState> {
  final StatisticUseCase _useCase;

  StatisticCubit(this._useCase) : super(const StatisticInitial());

  Future<void> getStatistic() async {
    emit(const StatisticLoading());

    final result = await _useCase();

    result.fold(
      (failure) => emit(StatisticFailure(failure.message)),
      (message) => emit(StatisticSuccess(message)),
    );
  }
}
