class DailyStat {
  final String date;
  final String? day;
  final int present;
  final int late;
  final int absent;
  final double rate;

  DailyStat({
    required this.date,
    this.day,
    required this.present,
    required this.late,
    required this.absent,
    required this.rate,
  });

  factory DailyStat.fromJson(Map<String, dynamic> json) {
    return DailyStat(
      date: json['date'] ?? '',
      day: json['day'],
      present: json['present'] ?? 0,
      late: json['late'] ?? 0,
      absent: json['absent'] ?? 0,
      rate: (json['rate'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      if (day != null) 'day': day,
      'present': present,
      'late': late,
      'absent': absent,
      'rate': rate,
    };
  }
}

class WeeklyAverage {
  final double averagePresent;
  final double averageLate;
  final double averageAbsent;
  final double averageRate;

  WeeklyAverage({
    required this.averagePresent,
    required this.averageLate,
    required this.averageAbsent,
    required this.averageRate,
  });

  factory WeeklyAverage.fromJson(Map<String, dynamic> json) {
    return WeeklyAverage(
      averagePresent: (json['averagePresent'] ?? 0).toDouble(),
      averageLate: (json['averageLate'] ?? 0).toDouble(),
      averageAbsent: (json['averageAbsent'] ?? 0).toDouble(),
      averageRate: (json['averageRate'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'averagePresent': averagePresent,
      'averageLate': averageLate,
      'averageAbsent': averageAbsent,
      'averageRate': averageRate,
    };
  }
}

class WeeklyAnalyticsData {
  final String startDate;
  final String endDate;
  final List<DailyStat> dailyStats;
  final WeeklyAverage weeklyAverage;

  WeeklyAnalyticsData({
    required this.startDate,
    required this.endDate,
    required this.dailyStats,
    required this.weeklyAverage,
  });

  factory WeeklyAnalyticsData.fromJson(Map<String, dynamic> json) {
    return WeeklyAnalyticsData(
      startDate: json['startDate'] ?? '',
      endDate: json['endDate'] ?? '',
      dailyStats: (json['dailyStats'] as List<dynamic>?)
              ?.map((item) => DailyStat.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      weeklyAverage: WeeklyAverage.fromJson(json['weeklyAverage'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startDate': startDate,
      'endDate': endDate,
      'dailyStats': dailyStats.map((stat) => stat.toJson()).toList(),
      'weeklyAverage': weeklyAverage.toJson(),
    };
  }
}

class WeeklyAnalyticsResponse {
  final bool success;
  final WeeklyAnalyticsData data;

  WeeklyAnalyticsResponse({
    required this.success,
    required this.data,
  });

  factory WeeklyAnalyticsResponse.fromJson(Map<String, dynamic> json) {
    return WeeklyAnalyticsResponse(
      success: json['success'] ?? false,
      data: WeeklyAnalyticsData.fromJson(json['data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data.toJson(),
    };
  }
}
