import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/attendances/data/data_sources/attendance_data_source.dart';
import 'package:mobile/features/attendances/data/models/add_attendance_items_request_model.dart';
import 'package:mobile/features/attendances/domain/entities/add_attendance_items_entity.dart';
import 'package:mobile/features/attendances/domain/entities/add_attendance_items_request_entity.dart';
import 'package:mobile/features/attendances/domain/entities/attendance_history_entity.dart';
import 'package:mobile/features/attendances/domain/entities/attendance_items_entity.dart';
import 'package:mobile/features/attendances/domain/entities/checkin_entity.dart';
import 'package:mobile/features/attendances/domain/entities/checkout_entity.dart';
import 'package:mobile/features/attendances/domain/entities/general_store_lists_entity.dart';
import 'package:mobile/features/attendances/domain/entities/import_attendance_items_entity.dart';
import 'package:mobile/features/attendances/domain/entities/part_lists_entity.dart';
import 'package:mobile/features/attendances/domain/entities/statistic_entity.dart';
import 'package:mobile/features/attendances/domain/repositories/attendance_repository.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceDataSource _dataSource;

  AttendanceRepositoryImpl({required AttendanceDataSource dataSource})
    : _dataSource = dataSource;

  // Check-in
  @override
  ResultFuture<CheckinEntity> checkin({
    required String checkinLatitude,
    required String checkinLongitude,
    required String checkinTime,
    required File checkinPhoto,
    int? generalStoreId,
    String? storeName,
    required String personInChargeName,
    required String personInChargePhone,
  }) async {
    final result = await _dataSource.checkin(
      checkinLatitude: checkinLatitude,
      checkinLongitude: checkinLongitude,
      checkinTime: checkinTime,
      checkinPhoto: checkinPhoto,
      generalStoreId: generalStoreId,
      storeName: storeName,
      personInChargeName: personInChargeName,
      personInChargePhone: personInChargePhone,
    );

    return result.fold((failure) => left(failure), (checkinModel) async {
      return right(checkinModel.toEntity());
    });
  }

  // Check-out
  @override
  ResultFuture<CheckoutEntity> checkout({
    required String checkoutLatitude,
    required String checkoutLongitude,
    required String checkoutTime,
    required File checkoutPhoto,
    String? paymentMethod,
  }) async {
    final result = await _dataSource.checkout(
      checkoutLatitude: checkoutLatitude,
      checkoutLongitude: checkoutLongitude,
      checkoutTime: checkoutTime,
      checkoutPhoto: checkoutPhoto,
      paymentMethod: paymentMethod,
    );

    return result.fold((failure) => left(failure), (checkoutModel) async {
      return right(checkoutModel.toEntity());
    });
  }

  // Add Attendance Items to Specific Attendance ID
  @override
  ResultFuture<AddAttendanceItemsEntity> addAttendanceItems({
    required int attendanceId,
    required List<AddAttendanceItemsRequestEntity> items,
  }) async {
    final requestValue = AddAttendanceItemsRequestModel(
      items: items.map((e) {
        return AddAttendanceItemRequestModel(
          kodePart: e.kodePart,
          quantity: e.quantity,
          notes: e.notes,
        );
      }).toList(),
    );

    final result = await _dataSource.addAttendanceItems(
      attendanceId: attendanceId,
      body: requestValue,
    );

    return result.fold((failure) => left(failure), (
      addAttendanceItemsModel,
    ) async {
      return right(addAttendanceItemsModel.toEntity());
    });
  }

  // Import Attendance Items from Excel File
  @override
  ResultFuture<ImportAttendanceItemsEntity> importAttendanceItems({
    required int attendanceId,
    required File file,
  }) async {
    final result = await _dataSource.importAttendanceItems(
      attendanceId: attendanceId,
      file: file,
    );

    return result.fold((failure) => left(failure), (
      importAttendanceItemsModel,
    ) async {
      return right(importAttendanceItemsModel.toEntity());
    });
  }

  // Get Attendance Items by Attendance ID
  @override
  ResultFuture<AttendanceItemsEntity> getAttendanceItems(
    int attendanceId,
  ) async {
    final result = await _dataSource.getAttendanceItems(attendanceId);

    return result.fold((failure) => left(failure), (
      attendanceItemsModel,
    ) async {
      return right(attendanceItemsModel.toEntity());
    });
  }

  // Get Attendance Statistics by Specific Date
  @override
  ResultFuture<StatisticEntity> getStatistics(String date) async {
    final result = await _dataSource.getStatistics(date);

    return result.fold((failure) => left(failure), (statisticModel) async {
      return right(statisticModel.toEntity());
    });
  }

  // Get Attendance History by Specific Date
  @override
  ResultFuture<AttendanceHistoryEntity> getDailyHistory(String date) async {
    final result = await _dataSource.getDailyHistory(date);

    return result.fold((failure) => left(failure), (
      attendanceHistoryModel,
    ) async {
      return right(attendanceHistoryModel.toEntity());
    });
  }

  // Get Part Lists by Specific Keyword
  @override
  ResultFuture<PartListsEntity> getPartLists(String keyword) async {
    final result = await _dataSource.getPartLists(keyword);

    return result.fold((failure) => left(failure), (partListsModel) async {
      return right(partListsModel.toEntity());
    });
  }

  // Get General Store Lists by Specific Keyword
  @override
  ResultFuture<GeneralStoreListsEntity> getGeneralStoreLists(
    String keyword,
  ) async {
    final result = await _dataSource.getGeneralStoreLists(keyword);

    return result.fold((failure) => left(failure), (
      generalStoreListsModel,
    ) async {
      return right(generalStoreListsModel.toEntity());
    });
  }
}
