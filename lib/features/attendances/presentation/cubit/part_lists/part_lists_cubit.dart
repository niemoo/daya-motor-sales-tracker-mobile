import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/attendances/domain/use_cases/part_lists_use_case.dart';
import 'package:mobile/features/attendances/presentation/cubit/part_lists/part_lists_state.dart';

class PartListsCubit extends Cubit<PartListsState> {
  final PartListsUseCase _useCase;

  PartListsCubit(this._useCase) : super(PartListsInitial());

  Future<void> getPartLists({required String keyword}) async {
    emit(PartListsLoading());

    final result = await _useCase(keyword);

    result.fold(
      (failure) => emit(PartListsFailure(failure.message)),
      (data) => emit(PartListsSuccess(data)),
    );
  }
}
