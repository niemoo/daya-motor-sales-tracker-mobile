import 'package:equatable/equatable.dart';

class PartListsEntity extends Equatable {
  final bool success;
  final String message;
  final int totalData;
  final List<PartListsDataEntity> data;

  const PartListsEntity({
    required this.success,
    required this.message,
    required this.totalData,
    required this.data,
  });

  @override
  List<Object?> get props => [success, message, data];
}

class PartListsDataEntity extends Equatable {
  final String kodePart;
  final String deskripsiPart;

  const PartListsDataEntity({
    required this.kodePart,
    required this.deskripsiPart,
  });

  @override
  List<Object?> get props => [kodePart, deskripsiPart];
}
