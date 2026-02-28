import 'dart:io';

import 'package:dio/dio.dart';
import 'package:mobile/features/attendances/data/models/checkin_model.dart';
import 'package:mobile/features/attendances/data/models/checkout_model.dart';
import 'package:retrofit/retrofit.dart';

part 'attendance_service.g.dart';

@RestApi()
abstract class AttendanceService {
  factory AttendanceService(Dio dio, {String baseUrl}) = _AttendanceService;

  @POST('/attendance/checkin')
  @MultiPart()
  Future<CheckinModel> checkin({
    @Part(name: 'checkin_latitude') required String checkinLatitude,
    @Part(name: 'checkin_longitude') required String checkinLongitude,
    @Part(name: 'checkin_time') required String checkinTime,
    @Part(name: 'checkin_photo') required File checkinPhoto,
    @Part(name: 'store_name') required String storeName,
    @Part(name: 'person_in_charge_name') required String personInChargeName,
    @Part(name: 'person_in_charge_phone') required String personInChargePhone,
  });

  @POST('/attendance/checkout')
  @MultiPart()
  Future<CheckoutModel> checkout({
    @Part(name: 'checkout_latitude') required String checkoutLatitude,
    @Part(name: 'checkout_longitude') required String checkoutLongitude,
    @Part(name: 'checkout_time') required String checkoutTime,
    @Part(name: 'checkout_photo') required File checkoutPhoto,
  });
}
