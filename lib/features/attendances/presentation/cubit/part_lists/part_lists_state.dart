import 'package:equatable/equatable.dart';
import 'package:mobile/features/attendances/domain/entities/part_lists_entity.dart';

sealed class PartListsState extends Equatable {
  const PartListsState();

  @override
  List<Object?> get props => [];
}

class PartListsInitial extends PartListsState {
  const PartListsInitial();
}

class PartListsLoading extends PartListsState {
  const PartListsLoading();
}

class PartListsSuccess extends PartListsState {
  final PartListsEntity data;

  const PartListsSuccess(this.data);

  @override
  List<Object?> get props => [data];
}

class PartListsFailure extends PartListsState {
  final String message;

  const PartListsFailure(this.message);

  @override
  List<Object?> get props => [message];
}
