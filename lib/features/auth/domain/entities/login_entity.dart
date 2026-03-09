import 'package:equatable/equatable.dart';

class LoginEntity extends Equatable {
  final bool success;
  final String message;
  final LoginDataEntity data;

  const LoginEntity({
    required this.success,
    required this.message,
    required this.data,
  });

  @override
  List<Object?> get props => [success, message, data];
}

class LoginDataEntity extends Equatable {
  final LoginUserEntity user;
  final String token;
  final LoginAttendanceStatusEntity attendanceStatus;

  const LoginDataEntity({
    required this.user,
    required this.token,
    required this.attendanceStatus,
  });

  @override
  List<Object?> get props => [user, token, attendanceStatus];
}

class LoginUserEntity extends Equatable {
  final int id;
  final String name;
  final String email;
  final String role;

  const LoginUserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  @override
  List<Object?> get props => [id, name, email, role];
}

class LoginAttendanceStatusEntity extends Equatable {
  final bool canCheckin;
  final bool canCheckout;
  final bool isCheckedIn;
  final bool isCheckedOut;
  final String? lastCheckinAt;
  final String? lastCheckoutAt;
  final LoginCurrentStoreEntity? currentStore;
  final String message;

  const LoginAttendanceStatusEntity({
    required this.canCheckin,
    required this.canCheckout,
    required this.isCheckedIn,
    required this.isCheckedOut,
    this.lastCheckinAt,
    this.lastCheckoutAt,
    this.currentStore,
    required this.message,
  });

  @override
  List<Object?> get props => [
    canCheckin,
    canCheckout,
    isCheckedIn,
    isCheckedOut,
    lastCheckinAt,
    lastCheckoutAt,
    currentStore,
    message,
  ];
}

class LoginCurrentStoreEntity extends Equatable {
  final int attendanceId;
  final String storeName;
  final String checkinTime;

  const LoginCurrentStoreEntity({
    required this.attendanceId,
    required this.storeName,
    required this.checkinTime,
  });

  @override
  List<Object?> get props => [attendanceId, storeName, checkinTime];
}
