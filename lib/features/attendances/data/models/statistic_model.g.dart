// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistic_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticModel _$StatisticModelFromJson(Map<String, dynamic> json) =>
    StatisticModel(
      success: json['success'] as bool,
      data: StatisticDataModel.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$StatisticModelToJson(StatisticModel instance) =>
    <String, dynamic>{'success': instance.success, 'data': instance.data};

StatisticDataModel _$StatisticDataModelFromJson(Map<String, dynamic> json) =>
    StatisticDataModel(
      today: TodayStatsModel.fromJson(json['today'] as Map<String, dynamic>),
      weekly: WeeklyStatsModel.fromJson(json['weekly'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$StatisticDataModelToJson(StatisticDataModel instance) =>
    <String, dynamic>{'today': instance.today, 'weekly': instance.weekly};

TodayStatsModel _$TodayStatsModelFromJson(Map<String, dynamic> json) =>
    TodayStatsModel(
      date: json['date'] as String,
      dateLabel: json['date_label'] as String,
      totalVisits: (json['total_visits'] as num).toInt(),
      completed: (json['completed'] as num).toInt(),
      ongoing: (json['ongoing'] as num).toInt(),
    );

Map<String, dynamic> _$TodayStatsModelToJson(TodayStatsModel instance) =>
    <String, dynamic>{
      'date': instance.date,
      'date_label': instance.dateLabel,
      'total_visits': instance.totalVisits,
      'completed': instance.completed,
      'ongoing': instance.ongoing,
    };

WeeklyStatsModel _$WeeklyStatsModelFromJson(Map<String, dynamic> json) =>
    WeeklyStatsModel(
      totalVisits: (json['total_visits'] as num).toInt(),
      averagePerDay: (json['average_per_day'] as num).toDouble(),
      days: (json['days'] as List<dynamic>)
          .map((e) => WeeklyDayModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$WeeklyStatsModelToJson(WeeklyStatsModel instance) =>
    <String, dynamic>{
      'total_visits': instance.totalVisits,
      'average_per_day': instance.averagePerDay,
      'days': instance.days,
    };

WeeklyDayModel _$WeeklyDayModelFromJson(Map<String, dynamic> json) =>
    WeeklyDayModel(
      date: json['date'] as String,
      dateLabel: json['date_label'] as String,
      dayShort: json['day_short'] as String,
      visits: (json['visits'] as num).toInt(),
      isToday: json['is_today'] as bool,
    );

Map<String, dynamic> _$WeeklyDayModelToJson(WeeklyDayModel instance) =>
    <String, dynamic>{
      'date': instance.date,
      'date_label': instance.dateLabel,
      'day_short': instance.dayShort,
      'visits': instance.visits,
      'is_today': instance.isToday,
    };
