import 'dart:io';
import 'package:dio/dio.dart';
import 'package:mobile/features/attendances/data/models/add_attendance_items_model.dart';
import 'package:mobile/features/attendances/data/models/add_attendance_items_request_model.dart';
import 'package:mobile/features/attendances/data/models/attendance_items_model.dart';
import 'package:mobile/features/attendances/data/models/checkin_model.dart';
import 'package:mobile/features/attendances/data/models/checkout_model.dart';
import 'package:mobile/features/attendances/data/models/attendance_history_model.dart';
import 'package:mobile/features/attendances/data/models/general_store_lists_model.dart';
import 'package:mobile/features/attendances/data/models/import_attendance_items_model.dart';
import 'package:mobile/features/attendances/data/models/part_lists_model.dart';
import 'package:mobile/features/attendances/data/models/statistic_model.dart';
import 'package:retrofit/retrofit.dart';

part 'attendance_service.g.dart';

@RestApi()
abstract class AttendanceService {
  factory AttendanceService(Dio dio, {String baseUrl}) = _AttendanceService;

  // Check-in
  @POST('/checkin')
  @MultiPart()
  Future<CheckinModel> checkin({
    @Part(name: 'checkin_latitude') required String checkinLatitude,
    @Part(name: 'checkin_longitude') required String checkinLongitude,
    @Part(name: 'checkin_time') required String checkinTime,
    @Part(name: 'checkin_photo') required File checkinPhoto,
    @Part(name: 'general_store_id') int? generalStoreId,
    @Part(name: 'store_name') String? storeName,
    @Part(name: 'pic_name') required String personInChargeName,
    @Part(name: 'pic_phone') required String personInChargePhone,
  });

  // Check-out
  @POST('/checkout')
  @MultiPart()
  Future<CheckoutModel> checkout({
    @Part(name: 'checkout_latitude') required String checkoutLatitude,
    @Part(name: 'checkout_longitude') required String checkoutLongitude,
    @Part(name: 'checkout_time') required String checkoutTime,
    @Part(name: 'checkout_photo') required File checkoutPhoto,
    @Part(name: 'payment_method') String? paymentMethod,
  });

  // Add Attendance Items to Specific Attendance ID
  @POST('/attendances/{attendance_id}/items')
  Future<AddAttendanceItemsModel> addAttendanceItems({
    @Path('attendance_id') required int attendanceId,
    @Body() required AddAttendanceItemsRequestModel body,
  });

  // Import Attendance Items from Excel File
  @POST('/attendances/{attendance_id}/items/import')
  @MultiPart()
  Future<ImportAttendanceItemsModel> importAttendanceItems({
    @Path('attendance_id') required int attendanceId,
    @Part(name: 'file') required File file,
  });

  // Get Attendance Items by Attendance ID
  @GET('/attendances/{attendance_id}/items')
  Future<AttendanceItemsModel> getAttendanceItems(
    @Path('attendance_id') int attendanceId,
  );

  // Get Attendance History by Specific Date
  @GET('/history/daily')
  Future<AttendanceHistoryModel> getDailyHistory(@Query('date') String date);

  // Get Attendance Statistics by Specific Date
  @GET('/statistics')
  Future<StatisticModel> getStatistics(@Query('date') String date);

  // Get Parts List by Specific Keyword
  @GET('/parts')
  Future<PartListsModel> getPartsList(@Query('search') String keyword);

  // Get General Store List by Specific Keyword
  @GET('/general-stores')
  Future<GeneralStoreListsModel> getGeneralStoresList(
    @Query('search') String keyword,
  );
}
