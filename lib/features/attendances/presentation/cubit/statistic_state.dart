import 'package:equatable/equatable.dart';
import 'package:mobile/features/attendances/domain/entities/statistic_entity.dart';

sealed class StatisticState extends Equatable {
  const StatisticState();

  @override
  List<Object?> get props => [];
}

class StatisticInitial extends StatisticState {
  const StatisticInitial();
}

class StatisticLoading extends StatisticState {
  const StatisticLoading();
}

class StatisticSuccess extends StatisticState {
  final StatisticEntity message;

  const StatisticSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class StatisticFailure extends StatisticState {
  final String message;

  const StatisticFailure(this.message);

  @override
  List<Object?> get props => [message];
}
