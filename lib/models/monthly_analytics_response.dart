class MonthlyAverage {
  final double averagePresent;
  final double averageLate;
  final double averageAbsent;
  final double averageRate;

  MonthlyAverage({
    required this.averagePresent,
    required this.averageLate,
    required this.averageAbsent,
    required this.averageRate,
  });

  factory MonthlyAverage.fromJson(Map<String, dynamic> json) {
    return MonthlyAverage(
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

class DailyStat {
  final String date;
  final int present;
  final int late;
  final int absent;
  final double rate;

  DailyStat({
    required this.date,
    required this.present,
    required this.late,
    required this.absent,
    required this.rate,
  });

  factory DailyStat.fromJson(Map<String, dynamic> json) {
    return DailyStat(
      date: json['date'] ?? '',
      present: json['present'] ?? 0,
      late: json['late'] ?? 0,
      absent: json['absent'] ?? 0,
      rate: (json['rate'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'present': present,
      'late': late,
      'absent': absent,
      'rate': rate,
    };
  }
}

class MonthlyAnalyticsData {
  final String startDate;
  final String endDate;
  final List<DailyStat> dailyStats;
  final MonthlyAverage monthlyAverage;

  MonthlyAnalyticsData({
    required this.startDate,
    required this.endDate,
    required this.dailyStats,
    required this.monthlyAverage,
  });

  factory MonthlyAnalyticsData.fromJson(Map<String, dynamic> json) {
    return MonthlyAnalyticsData(
      startDate: json['startDate'] ?? '',
      endDate: json['endDate'] ?? '',
      dailyStats: (json['dailyStats'] as List<dynamic>?)
              ?.map((item) => DailyStat.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      monthlyAverage: MonthlyAverage.fromJson(json['monthlyAverage'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startDate': startDate,
      'endDate': endDate,
      'dailyStats': dailyStats.map((stat) => stat.toJson()).toList(),
      'monthlyAverage': monthlyAverage.toJson(),
    };
  }
}

class MonthlyAnalyticsResponse {
  final bool success;
  final MonthlyAnalyticsData data;

  MonthlyAnalyticsResponse({
    required this.success,
    required this.data,
  });

  factory MonthlyAnalyticsResponse.fromJson(Map<String, dynamic> json) {
    return MonthlyAnalyticsResponse(
      success: json['success'] ?? false,
      data: MonthlyAnalyticsData.fromJson(json['data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data.toJson(),
    };
  }
}
