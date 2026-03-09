import 'package:json_annotation/json_annotation.dart';
import 'package:mobile/features/attendances/domain/entities/statistic_entity.dart';

part 'statistic_model.g.dart';

@JsonSerializable()
class StatisticModel {
  @JsonKey(name: 'success')
  final bool success;

  @JsonKey(name: 'data')
  final StatisticDataModel data;

  const StatisticModel({required this.success, required this.data});

  factory StatisticModel.fromJson(Map<String, dynamic> json) =>
      _$StatisticModelFromJson(json);

  Map<String, dynamic> toJson() => _$StatisticModelToJson(this);

  StatisticEntity toEntity() {
    return StatisticEntity(success: success, data: data.toEntity());
  }
}

@JsonSerializable()
class StatisticDataModel {
  @JsonKey(name: 'today')
  final TodayStatsModel today;

  @JsonKey(name: 'weekly')
  final WeeklyStatsModel weekly;

  const StatisticDataModel({required this.today, required this.weekly});

  factory StatisticDataModel.fromJson(Map<String, dynamic> json) =>
      _$StatisticDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$StatisticDataModelToJson(this);

  StatisticDataEntity toEntity() {
    return StatisticDataEntity(
      today: today.toEntity(),
      weekly: weekly.toEntity(),
    );
  }
}

@JsonSerializable()
class TodayStatsModel {
  @JsonKey(name: 'date')
  final String date;

  @JsonKey(name: 'date_label')
  final String dateLabel;

  @JsonKey(name: 'total_visits')
  final int totalVisits;

  @JsonKey(name: 'completed')
  final int completed;

  @JsonKey(name: 'ongoing')
  final int ongoing;

  const TodayStatsModel({
    required this.date,
    required this.dateLabel,
    required this.totalVisits,
    required this.completed,
    required this.ongoing,
  });

  factory TodayStatsModel.fromJson(Map<String, dynamic> json) =>
      _$TodayStatsModelFromJson(json);

  Map<String, dynamic> toJson() => _$TodayStatsModelToJson(this);

  TodayStatsEntity toEntity() {
    return TodayStatsEntity(
      date: date,
      dateLabel: dateLabel,
      totalVisits: totalVisits,
      completed: completed,
      ongoing: ongoing,
    );
  }
}

@JsonSerializable()
class WeeklyStatsModel {
  @JsonKey(name: 'total_visits')
  final int totalVisits;

  @JsonKey(name: 'average_per_day')
  final double averagePerDay;

  @JsonKey(name: 'days')
  final List<WeeklyDayModel> days;

  const WeeklyStatsModel({
    required this.totalVisits,
    required this.averagePerDay,
    required this.days,
  });

  factory WeeklyStatsModel.fromJson(Map<String, dynamic> json) =>
      _$WeeklyStatsModelFromJson(json);

  Map<String, dynamic> toJson() => _$WeeklyStatsModelToJson(this);

  WeeklyStatsEntity toEntity() {
    return WeeklyStatsEntity(
      totalVisits: totalVisits,
      averagePerDay: averagePerDay,
      days: days.map((e) => e.toEntity()).toList(),
    );
  }
}

@JsonSerializable()
class WeeklyDayModel {
  @JsonKey(name: 'date')
  final String date;

  @JsonKey(name: 'date_label')
  final String dateLabel;

  @JsonKey(name: 'day_short')
  final String dayShort;

  @JsonKey(name: 'visits')
  final int visits;

  @JsonKey(name: 'is_today')
  final bool isToday;

  const WeeklyDayModel({
    required this.date,
    required this.dateLabel,
    required this.dayShort,
    required this.visits,
    required this.isToday,
  });

  factory WeeklyDayModel.fromJson(Map<String, dynamic> json) =>
      _$WeeklyDayModelFromJson(json);

  Map<String, dynamic> toJson() => _$WeeklyDayModelToJson(this);

  WeeklyDayEntity toEntity() {
    return WeeklyDayEntity(
      date: date,
      dateLabel: dateLabel,
      dayShort: dayShort,
      visits: visits,
      isToday: isToday,
    );
  }
}
