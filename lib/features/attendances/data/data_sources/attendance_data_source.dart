import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mobile/core/errors/api_error_handler.dart';
import 'package:mobile/core/errors/api_failure.dart';
import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/attendances/data/models/add_attendance_items_model.dart';
import 'package:mobile/features/attendances/data/models/add_attendance_items_request_model.dart';
import 'package:mobile/features/attendances/data/models/attendance_history_model.dart';
import 'package:mobile/features/attendances/data/models/attendance_items_model.dart';
import 'package:mobile/features/attendances/data/models/checkin_model.dart';
import 'package:mobile/features/attendances/data/models/checkout_model.dart';
import 'package:mobile/features/attendances/data/models/general_store_lists_model.dart';
import 'package:mobile/features/attendances/data/models/import_attendance_items_model.dart';
import 'package:mobile/features/attendances/data/models/part_lists_model.dart';
import 'package:mobile/features/attendances/data/models/statistic_model.dart';
import 'package:mobile/features/attendances/data/services/attendance_service.dart';

abstract class AttendanceDataSource {
  // Check-in
  ResultFuture<CheckinModel> checkin({
    required String checkinLatitude,
    required String checkinLongitude,
    required String checkinTime,
    required File checkinPhoto,
    int? generalStoreId,
    String? storeName,
    required String personInChargeName,
    required String personInChargePhone,
  });

  // Check-out
  ResultFuture<CheckoutModel> checkout({
    required String checkoutLatitude,
    required String checkoutLongitude,
    required String checkoutTime,
    required File checkoutPhoto,
    String? paymentMethod,
  });

  // Add Attendance Items to Specific Attendance ID
  ResultFuture<AddAttendanceItemsModel> addAttendanceItems({
    required int attendanceId,
    required AddAttendanceItemsRequestModel body,
  });

  // Import Attendance Items from Excel File
  ResultFuture<ImportAttendanceItemsModel> importAttendanceItems({
    required int attendanceId,
    required File file,
  });

  // Get Attendance Items by Attendance ID
  ResultFuture<AttendanceItemsModel> getAttendanceItems(int attendanceId);

  // Get Attendance Statistics by Specific Date
  ResultFuture<StatisticModel> getStatistics(String date);

  // Get Attendance History by Specific Date
  ResultFuture<AttendanceHistoryModel> getDailyHistory(String date);

  // Get Part Lists by Specific Keyword
  ResultFuture<PartListsModel> getPartLists(String keyword);

  // Get General Store Lists by Specific Keyword
  ResultFuture<GeneralStoreListsModel> getGeneralStoreLists(String keyword);
}

class AttendanceDataSourceImpl implements AttendanceDataSource {
  final AttendanceService _service;

  AttendanceDataSourceImpl(AttendanceService service) : _service = service;

  // Check-in
  @override
  ResultFuture<CheckinModel> checkin({
    required String checkinLatitude,
    required String checkinLongitude,
    required String checkinTime,
    required File checkinPhoto,
    int? generalStoreId,
    String? storeName,
    required String personInChargeName,
    required String personInChargePhone,
  }) async {
    try {
      final result = await _service.checkin(
        checkinLatitude: checkinLatitude,
        checkinLongitude: checkinLongitude,
        checkinTime: checkinTime,
        checkinPhoto: checkinPhoto,
        generalStoreId: generalStoreId,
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

  // Check-out
  @override
  ResultFuture<CheckoutModel> checkout({
    required String checkoutLatitude,
    required String checkoutLongitude,
    required String checkoutTime,
    required File checkoutPhoto,
    String? paymentMethod,
  }) async {
    try {
      final result = await _service.checkout(
        checkoutLatitude: checkoutLatitude,
        checkoutLongitude: checkoutLongitude,
        checkoutTime: checkoutTime,
        checkoutPhoto: checkoutPhoto,
        paymentMethod: paymentMethod,
      );
      return right(result);
    } on DioException catch (e) {
      return left(ApiErrorHandler.handle(e));
    } catch (e) {
      return left(UnexpectedFailure(message: e.toString()));
    }
  }

  // Add Attendance Items to Specific Attendance ID
  @override
  ResultFuture<AddAttendanceItemsModel> addAttendanceItems({
    required int attendanceId,
    required AddAttendanceItemsRequestModel body,
  }) async {
    try {
      final result = await _service.addAttendanceItems(
        attendanceId: attendanceId,
        body: body,
      );
      return right(result);
    } on DioException catch (e) {
      return left(ApiErrorHandler.handle(e));
    } catch (e) {
      return left(UnexpectedFailure(message: e.toString()));
    }
  }

  // Import Attendance Items from Excel File
  @override
  ResultFuture<ImportAttendanceItemsModel> importAttendanceItems({
    required int attendanceId,
    required File file,
  }) async {
    try {
      final result = await _service.importAttendanceItems(
        attendanceId: attendanceId,
        file: file,
      );
      return right(result);
    } on DioException catch (e) {
      return left(ApiErrorHandler.handle(e));
    } catch (e) {
      return left(UnexpectedFailure(message: e.toString()));
    }
  }

  // Get Attendance Items by Attendance ID
  @override
  ResultFuture<AttendanceItemsModel> getAttendanceItems(
    int attendanceId,
  ) async {
    try {
      final result = await _service.getAttendanceItems(attendanceId);
      return right(result);
    } on DioException catch (e) {
      return left(ApiErrorHandler.handle(e));
    } catch (e) {
      return left(UnexpectedFailure(message: e.toString()));
    }
  }

  // Get Attendance Statistics by Specific Date
  @override
  ResultFuture<StatisticModel> getStatistics(String date) async {
    try {
      final result = await _service.getStatistics(date);
      return right(result);
    } on DioException catch (e) {
      return left(ApiErrorHandler.handle(e));
    } catch (e) {
      return left(UnexpectedFailure(message: e.toString()));
    }
  }

  // Get Attendance History by Specific Date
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

  // Get Part Lists by Specific Keyword
  @override
  ResultFuture<PartListsModel> getPartLists(String keyword) async {
    try {
      final result = await _service.getPartsList(keyword);
      return right(result);
    } on DioException catch (e) {
      return left(ApiErrorHandler.handle(e));
    } catch (e) {
      return left(UnexpectedFailure(message: e.toString()));
    }
  }

  // Get General Store Lists by Specific Keyword
  @override
  ResultFuture<GeneralStoreListsModel> getGeneralStoreLists(
    String keyword,
  ) async {
    try {
      final result = await _service.getGeneralStoresList(keyword);
      return right(result);
    } on DioException catch (e) {
      return left(ApiErrorHandler.handle(e));
    } catch (e) {
      return left(UnexpectedFailure(message: e.toString()));
    }
  }
}
