import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/attendances/domain/use_cases/general_store_lists_use_case.dart';
import 'package:mobile/features/attendances/presentation/cubit/general_store_lists/general_store_lists_state.dart';

class GeneralStoreListsCubit extends Cubit<GeneralStoreListsState> {
  final GeneralStoreListsUseCase _useCase;

  GeneralStoreListsCubit(this._useCase) : super(GeneralStoreListsInitial());

  Future<void> getGeneralStoreLists({required String keyword}) async {
    emit(GeneralStoreListsLoading());

    final result = await _useCase(keyword);

    result.fold(
      (failure) => emit(GeneralStoreListsFailure(failure.message)),
      (data) => emit(GeneralStoreListsSuccess(data)),
    );
  }
}
