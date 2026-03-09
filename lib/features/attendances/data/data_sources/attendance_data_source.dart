import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mobile/core/errors/api_error_handler.dart';
import 'package:mobile/core/errors/api_failure.dart';
import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/attendances/data/models/attendance_history_model.dart';
import 'package:mobile/features/attendances/data/models/checkin_model.dart';
import 'package:mobile/features/attendances/data/models/checkout_model.dart';
import 'package:mobile/features/attendances/data/models/statistic_model.dart';
import 'package:mobile/features/attendances/data/services/attendance_service.dart';

abstract class AttendanceDataSource {
  ResultFuture<CheckinModel> checkin({
    required String checkinLatitude,
    required String checkinLongitude,
    required String checkinTime,
    required File checkinPhoto,
    required String storeName,
    required String personInChargeName,
    required String personInChargePhone,
  });

  ResultFuture<CheckoutModel> checkout({
    required String checkoutLatitude,
    required String checkoutLongitude,
    required String checkoutTime,
    required File checkoutPhoto,
  });

  ResultFuture<StatisticModel> getStatistics();

  ResultFuture<AttendanceHistoryModel> getDailyHistory(String date);
}

class AttendanceDataSourceImpl implements AttendanceDataSource {
  final AttendanceService _service;

  AttendanceDataSourceImpl(AttendanceService service) : _service = service;

  @override
  ResultFuture<CheckinModel> checkin({
    required String checkinLatitude,
    required String checkinLongitude,
    required String checkinTime,
    required File checkinPhoto,
    required String storeName,
    required String personInChargeName,
    required String personInChargePhone,
  }) async {
    try {
      final result = await _service.checkin(
        checkinLatitude: checkinLatitude,
        checkinLongitude: checkinLongitude,
        checkinTime: checkinTime,
        checkinPhoto: checkinPhoto,
        storeName: storeName,
        personInChargeName: personInChargeName,
        personInChargePhone: personInChargePhone,
      );
      return right(result);
    } on DioException catch (e) {
      return left(ApiErrorHandler.handle(e));
    } catch (e) {
      return left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  ResultFuture<CheckoutModel> checkout({
    required String checkoutLatitude,
    required String checkoutLongitude,
    required String checkoutTime,
    required File checkoutPhoto,
  }) async {
    try {
      final result = await _service.checkout(
        checkoutLatitude: checkoutLatitude,
        checkoutLongitude: checkoutLongitude,
        checkoutTime: checkoutTime,
        checkoutPhoto: checkoutPhoto,
      );
      return right(result);
    } on DioException catch (e) {
      return left(ApiErrorHandler.handle(e));
    } catch (e) {
      return left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  ResultFuture<StatisticModel> getStatistics() async {
    try {
      final result = await _service.getStatistics();
      return right(result);
    } on DioException catch (e) {
      return left(ApiErrorHandler.handle(e));
    } catch (e) {
      return left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  ResultFuture<AttendanceHistoryModel> getDailyHistory(String date) async {
    try {
      final result = await _service.getDailyHistory(date);
      return right(result);
    } on DioException catch (e) {
      return left(ApiErrorHandler.handle(e));
    } catch (e) {
      return left(UnexpectedFailure(message: e.toString()));
    }
  }
}
