import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/attendances/domain/use_cases/checkin_use_case.dart';
import 'package:mobile/features/attendances/presentation/cubit/checkin_state.dart';

class CheckinCubit extends Cubit<CheckinState> {
  final CheckinUseCase _useCase;

  CheckinCubit(this._useCase) : super(const CheckinInitial());

  Future<void> checkin({
    required String checkinLatitude,
    required String checkinLongitude,
    required String checkinTime,
    required File checkinPhoto,
    required String storeName,
    required String personInChargeName,
    required String personInChargePhone,
  }) async {
    emit(const CheckinLoading());

    final result = await _useCase(
      CheckinParams(
        checkinLatitude: checkinLatitude,
        checkinLongitude: checkinLongitude,
        checkinTime: checkinTime,
        checkinPhoto: checkinPhoto,
        storeName: storeName,
        personInChargeName: personInChargeName,
        personInChargePhone: personInChargePhone,
      ),
    );

    result.fold(
      (failure) => emit(CheckinFailure(failure.message)),
      (message) => emit(CheckinSuccess(message)),
    );
  }
}
