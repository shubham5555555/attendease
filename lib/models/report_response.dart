class ReportResponse {
  final bool success;
  final ReportData data;
  final String? message;

  ReportResponse({
    required this.success,
    required this.data,
    this.message,
  });

  factory ReportResponse.fromJson(Map<String, dynamic> json) {
    return ReportResponse(
      success: json['success'] ?? false,
      data: ReportData.fromJson(json['data'] ?? {}),
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data.toJson(),
      'message': message,
    };
  }
}

class ReportData {
  final ReportSummary summary;
  final List<ReportRecord> records;
  final ReportMetadata metadata;

  ReportData({
    required this.summary,
    required this.records,
    required this.metadata,
  });

  factory ReportData.fromJson(Map<String, dynamic> json) {
    return ReportData(
      summary: ReportSummary.fromJson(json['summary'] ?? {}),
      records: (json['records'] as List<dynamic>?)
              ?.map((item) => ReportRecord.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      metadata: ReportMetadata.fromJson(json['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'summary': summary.toJson(),
      'records': records.map((record) => record.toJson()).toList(),
      'metadata': metadata.toJson(),
    };
  }
}

class ReportSummary {
  final int totalEmployees;
  final int presentToday;
  final int absentToday;
  final int lateToday;
  final int onLeave;
  final double averageHoursWorked;
  final double attendanceRate;

  ReportSummary({
    required this.totalEmployees,
    required this.presentToday,
    required this.absentToday,
    required this.lateToday,
    required this.onLeave,
    required this.averageHoursWorked,
    required this.attendanceRate,
  });

  factory ReportSummary.fromJson(Map<String, dynamic> json) {
    return ReportSummary(
      totalEmployees: json['totalEmployees'] ?? 0,
      presentToday: json['presentToday'] ?? 0,
      absentToday: json['absentToday'] ?? 0,
      lateToday: json['lateToday'] ?? 0,
      onLeave: json['onLeave'] ?? 0,
      averageHoursWorked: (json['averageHoursWorked'] ?? 0).toDouble(),
      attendanceRate: (json['attendanceRate'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalEmployees': totalEmployees,
      'presentToday': presentToday,
      'absentToday': absentToday,
      'lateToday': lateToday,
      'onLeave': onLeave,
      'averageHoursWorked': averageHoursWorked,
      'attendanceRate': attendanceRate,
    };
  }
}

class ReportRecord {
  final String employeeId;
  final String employeeName;
  final String? email;
  final String? department;
  final String? position;
  final String date;
  final String? punchInTime;
  final String? punchOutTime;
  final double? hoursWorked;
  final String status;
  final String? punchInLocation;
  final String? punchOutLocation;
  final String? notes;

  ReportRecord({
    required this.employeeId,
    required this.employeeName,
    this.email,
    this.department,
    this.position,
    required this.date,
    this.punchInTime,
    this.punchOutTime,
    this.hoursWorked,
    required this.status,
    this.punchInLocation,
    this.punchOutLocation,
    this.notes,
  });

  factory ReportRecord.fromJson(Map<String, dynamic> json) {
    return ReportRecord(
      employeeId: json['employeeId'] ?? json['_id'] ?? '',
      employeeName: json['employeeName'] ?? json['name'] ?? 'Unknown',
      email: json['email'],
      department: json['department'],
      position: json['position'],
      date: json['date'] ?? '',
      punchInTime: json['punchInTime'],
      punchOutTime: json['punchOutTime'],
      hoursWorked: json['hoursWorked'] != null
          ? (json['hoursWorked'] as num).toDouble()
          : null,
      status: json['status'] ?? 'unknown',
      punchInLocation: json['punchInLocation'],
      punchOutLocation: json['punchOutLocation'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employeeId': employeeId,
      'employeeName': employeeName,
      'email': email,
      'department': department,
      'position': position,
      'date': date,
      'punchInTime': punchInTime,
      'punchOutTime': punchOutTime,
      'hoursWorked': hoursWorked,
      'status': status,
      'punchInLocation': punchInLocation,
      'punchOutLocation': punchOutLocation,
      'notes': notes,
    };
  }
}

class ReportMetadata {
  final String period;
  final String startDate;
  final String endDate;
  final String generatedAt;
  final String generatedBy;
  final int totalRecords;

  ReportMetadata({
    required this.period,
    required this.startDate,
    required this.endDate,
    required this.generatedAt,
    required this.generatedBy,
    required this.totalRecords,
  });

  factory ReportMetadata.fromJson(Map<String, dynamic> json) {
    return ReportMetadata(
      period: json['period'] ?? 'custom',
      startDate: json['startDate'] ?? '',
      endDate: json['endDate'] ?? '',
      generatedAt: json['generatedAt'] ?? DateTime.now().toIso8601String(),
      generatedBy: json['generatedBy'] ?? '',
      totalRecords: json['totalRecords'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'period': period,
      'startDate': startDate,
      'endDate': endDate,
      'generatedAt': generatedAt,
      'generatedBy': generatedBy,
      'totalRecords': totalRecords,
    };
  }
}
