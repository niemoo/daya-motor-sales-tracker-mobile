import 'package:equatable/equatable.dart';

class StatisticEntity extends Equatable {
  final bool success;
  final StatisticDataEntity data;

  const StatisticEntity({required this.success, required this.data});

  @override
  List<Object?> get props => [success, data];
}

class StatisticDataEntity extends Equatable {
  final TodayStatsEntity today;
  final WeeklyStatsEntity weekly;

  const StatisticDataEntity({required this.today, required this.weekly});

  @override
  List<Object?> get props => [today, weekly];
}

class TodayStatsEntity extends Equatable {
  final String date;
  final String dateLabel;
  final int totalVisits;
  final int completed;
  final int ongoing;

  const TodayStatsEntity({
    required this.date,
    required this.dateLabel,
    required this.totalVisits,
    required this.completed,
    required this.ongoing,
  });

  @override
  List<Object?> get props => [date, dateLabel, totalVisits, completed, ongoing];
}

class WeeklyStatsEntity extends Equatable {
  final int totalVisits;
  final double averagePerDay;
  final List<WeeklyDayEntity> days;

  const WeeklyStatsEntity({
    required this.totalVisits,
    required this.averagePerDay,
    required this.days,
  });

  @override
  List<Object?> get props => [totalVisits, averagePerDay, days];
}

class WeeklyDayEntity extends Equatable {
  final String date;
  final String dateLabel;
  final String dayShort;
  final int visits;
  final bool isToday;

  const WeeklyDayEntity({
    required this.date,
    required this.dateLabel,
    required this.dayShort,
    required this.visits,
    required this.isToday,
  });

  @override
  List<Object?> get props => [date, dateLabel, dayShort, visits, isToday];
}
