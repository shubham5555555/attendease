class MonthlyStat {
  final String month;
  final int present;
  final int late;
  final int absent;
  final double rate;

  MonthlyStat({
    required this.month,
    required this.present,
    required this.late,
    required this.absent,
    required this.rate,
  });

  factory MonthlyStat.fromJson(Map<String, dynamic> json) {
    return MonthlyStat(
      month: json['month'] ?? '',
      present: json['present'] ?? 0,
      late: json['late'] ?? 0,
      absent: json['absent'] ?? 0,
      rate: (json['rate'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'month': month,
      'present': present,
      'late': late,
      'absent': absent,
      'rate': rate,
    };
  }
}

class YearlyAnalyticsData {
  final int year;
  final String startDate;
  final String endDate;
  final List<MonthlyStat> monthlyStats;

  YearlyAnalyticsData({
    required this.year,
    required this.startDate,
    required this.endDate,
    required this.monthlyStats,
  });

  factory YearlyAnalyticsData.fromJson(Map<String, dynamic> json) {
    return YearlyAnalyticsData(
      year: json['year'] ?? DateTime.now().year,
      startDate: json['startDate'] ?? '',
      endDate: json['endDate'] ?? '',
      monthlyStats: (json['monthlyStats'] as List<dynamic>?)
              ?.map((item) => MonthlyStat.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'year': year,
      'startDate': startDate,
      'endDate': endDate,
      'monthlyStats': monthlyStats.map((stat) => stat.toJson()).toList(),
    };
  }
}

class YearlyAnalyticsResponse {
  final bool success;
  final YearlyAnalyticsData data;

  YearlyAnalyticsResponse({
    required this.success,
    required this.data,
  });

  factory YearlyAnalyticsResponse.fromJson(Map<String, dynamic> json) {
    return YearlyAnalyticsResponse(
      success: json['success'] ?? false,
      data: YearlyAnalyticsData.fromJson(json['data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data.toJson(),
    };
  }
}
