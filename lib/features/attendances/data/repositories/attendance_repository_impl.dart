import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/attendances/data/data_sources/attendance_data_source.dart';
import 'package:mobile/features/attendances/domain/entities/attendance_history_entity.dart';
import 'package:mobile/features/attendances/domain/entities/checkin_entity.dart';
import 'package:mobile/features/attendances/domain/entities/checkout_entity.dart';
import 'package:mobile/features/attendances/domain/entities/statistic_entity.dart';
import 'package:mobile/features/attendances/domain/repositories/attendance_repository.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceDataSource _dataSource;

  AttendanceRepositoryImpl({required AttendanceDataSource dataSource})
    : _dataSource = dataSource;

  @override
  ResultFuture<CheckinDataEntity> checkin({
    required String checkinLatitude,
    required String checkinLongitude,
    required String checkinTime,
    required File checkinPhoto,
    required String storeName,
    required String personInChargeName,
    required String personInChargePhone,
  }) async {
    final result = await _dataSource.checkin(
      checkinLatitude: checkinLatitude,
      checkinLongitude: checkinLongitude,
      checkinTime: checkinTime,
      checkinPhoto: checkinPhoto,
      storeName: storeName,
      personInChargeName: personInChargeName,
      personInChargePhone: personInChargePhone,
    );

    return result.fold((failure) => left(failure), (checkinModel) async {
      return right(checkinModel.data.toEntity());
    });
  }

  @override
  ResultFuture<CheckoutDataEntity> checkout({
    required String checkoutLatitude,
    required String checkoutLongitude,
    required String checkoutTime,
    required File checkoutPhoto,
  }) async {
    final result = await _dataSource.checkout(
      checkoutLatitude: checkoutLatitude,
      checkoutLongitude: checkoutLongitude,
      checkoutTime: checkoutTime,
      checkoutPhoto: checkoutPhoto,
    );

    return result.fold((failure) => left(failure), (checkoutModel) async {
      return right(checkoutModel.data.toEntity());
    });
  }

  @override
  ResultFuture<StatisticEntity> getStatistics() async {
    final result = await _dataSource.getStatistics();

    return result.fold((failure) => left(failure), (statisticModel) async {
      return right(statisticModel.toEntity());
    });
  }

  @override
  ResultFuture<AttendanceHistoryEntity> getDailyHistory(String date) async {
    final result = await _dataSource.getDailyHistory(date);

    return result.fold((failure) => left(failure), (
      attendanceHistoryModel,
    ) async {
      return right(attendanceHistoryModel.toEntity());
    });
  }
}
