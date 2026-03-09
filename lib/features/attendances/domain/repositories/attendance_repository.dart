import 'dart:io';

import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/attendances/domain/entities/attendance_history_entity.dart';
import 'package:mobile/features/attendances/domain/entities/checkin_entity.dart';
import 'package:mobile/features/attendances/domain/entities/checkout_entity.dart';
import 'package:mobile/features/attendances/domain/entities/statistic_entity.dart';

abstract class AttendanceRepository {
  ResultFuture<CheckinDataEntity> checkin({
    required String checkinLatitude,
    required String checkinLongitude,
    required String checkinTime,
    required File checkinPhoto,
    required String storeName,
    required String personInChargeName,
    required String personInChargePhone,
  });

  ResultFuture<CheckoutDataEntity> checkout({
    required String checkoutLatitude,
    required String checkoutLongitude,
    required String checkoutTime,
    required File checkoutPhoto,
  });

  ResultFuture<StatisticEntity> getStatistics();

  ResultFuture<AttendanceHistoryEntity> getDailyHistory(String date);
}
