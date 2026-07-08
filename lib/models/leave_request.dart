import 'package:intl/intl.dart';

enum LeaveType { casual, sick, earned, unpaid, other }

extension LeaveTypeX on LeaveType {
  String get label {
    switch (this) {
      case LeaveType.casual:
        return 'Casual';
      case LeaveType.sick:
        return 'Sick';
      case LeaveType.earned:
        return 'Earned';
      case LeaveType.unpaid:
        return 'Unpaid';
      case LeaveType.other:
        return 'Other';
    }
  }

  String get apiValue => label.toLowerCase();
}

class LeaveRequest {
  final String id;
  final String employeeId;
  final LeaveType type;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String status; // pending, approved, rejected
  final DateTime createdAt;

  LeaveRequest({
    required this.id,
    required this.employeeId,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toApiBody() {
    final df = DateFormat('yyyy-MM-dd');
    return {
      'employeeId': employeeId,
      'type': type.apiValue,
      'startDate': df.format(startDate),
      'endDate': df.format(endDate),
      'reason': reason,
    };
  }

  factory LeaveRequest.fromJson(Map<String, dynamic> json) {
    final typeStr = (json['type'] ?? 'other').toString().toLowerCase();
    final map = {
      'casual': LeaveType.casual,
      'sick': LeaveType.sick,
      'earned': LeaveType.earned,
      'unpaid': LeaveType.unpaid,
      'other': LeaveType.other,
    };

    return LeaveRequest(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      employeeId: json['employeeId']?.toString() ?? '',
      type: map[typeStr] ?? LeaveType.other,
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      reason: json['reason']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
