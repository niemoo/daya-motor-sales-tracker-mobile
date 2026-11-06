import 'package:equatable/equatable.dart';
import 'package:mobile/features/attendances/domain/entities/general_store_lists_entity.dart';

sealed class GeneralStoreListsState extends Equatable {
  const GeneralStoreListsState();

  @override
  List<Object?> get props => [];
}

class GeneralStoreListsInitial extends GeneralStoreListsState {
  const GeneralStoreListsInitial();
}

class GeneralStoreListsLoading extends GeneralStoreListsState {
  const GeneralStoreListsLoading();
}

class GeneralStoreListsSuccess extends GeneralStoreListsState {
  final GeneralStoreListsEntity data;

  const GeneralStoreListsSuccess(this.data);

  @override
  List<Object?> get props => [data];
}

class GeneralStoreListsFailure extends GeneralStoreListsState {
  final String message;

  const GeneralStoreListsFailure(this.message);

  @override
  List<Object?> get props => [message];
}
