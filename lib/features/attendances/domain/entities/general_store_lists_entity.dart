import 'package:equatable/equatable.dart';

class GeneralStoreListsEntity extends Equatable {
  final bool success;
  final String message;
  final int totalData;
  final List<GeneralStoreListsDataEntity> data;

  const GeneralStoreListsEntity({
    required this.success,
    required this.message,
    required this.totalData,
    required this.data,
  });

  @override
  List<Object?> get props => [success, message, totalData, data];
}

class GeneralStoreListsDataEntity extends Equatable {
  final int id;
  final String name;

  const GeneralStoreListsDataEntity({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}
