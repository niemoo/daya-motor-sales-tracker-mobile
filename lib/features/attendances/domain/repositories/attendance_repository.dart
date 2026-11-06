import 'dart:io';

import 'package:mobile/core/utils/typedefs.dart';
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

abstract class AttendanceRepository {
  // Check-in
  ResultFuture<CheckinEntity> checkin({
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
  ResultFuture<CheckoutEntity> checkout({
    required String checkoutLatitude,
    required String checkoutLongitude,
    required String checkoutTime,
    required File checkoutPhoto,
    String? paymentMethod,
  });

  // Add Attendance Items to Specific Attendance ID
  ResultFuture<AddAttendanceItemsEntity> addAttendanceItems({
    required int attendanceId,
    required List<AddAttendanceItemsRequestEntity> items,
  });

  // Import Attendance Items from Excel File
  ResultFuture<ImportAttendanceItemsEntity> importAttendanceItems({
    required int attendanceId,
    required File file,
  });

  // Get Attendance Items by Attendance ID
  ResultFuture<AttendanceItemsEntity> getAttendanceItems(int attendanceId);

  // Get Attendance Statistics by Specific Date
  ResultFuture<StatisticEntity> getStatistics(String date);

  // Get Attendance History by Specific Date
  ResultFuture<AttendanceHistoryEntity> getDailyHistory(String date);

  // Get Part Lists by Specific Keyword
  ResultFuture<PartListsEntity> getPartLists(String keyword);

  // Get General Store Lists by Specific Keyword
  ResultFuture<GeneralStoreListsEntity> getGeneralStoreLists(String keyword);
}
