class Attendance {
  final String id;
  final String employeeId;
  final String employeeName;
  final DateTime punchInTime;
  final DateTime? punchOutTime;
  final String punchInPhoto;
  final String? punchOutPhoto;
  final String punchInLocation;
  final String? punchOutLocation;
  final double? punchInLatitude;
  final double? punchInLongitude;
  final double? punchOutLatitude;
  final double? punchOutLongitude;
  final String status; // 'present', 'absent', 'late'
  final double? hoursWorked;

  Attendance({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.punchInTime,
    this.punchOutTime,
    required this.punchInPhoto,
    this.punchOutPhoto,
    required this.punchInLocation,
    this.punchOutLocation,
    this.punchInLatitude,
    this.punchInLongitude,
    this.punchOutLatitude,
    this.punchOutLongitude,
    required this.status,
    this.hoursWorked,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'punchInTime': punchInTime.toIso8601String(),
      'punchOutTime': punchOutTime?.toIso8601String(),
      'punchInPhoto': punchInPhoto,
      'punchOutPhoto': punchOutPhoto,
      'punchInLocation': punchInLocation,
      'punchOutLocation': punchOutLocation,
      'punchInLatitude': punchInLatitude,
      'punchInLongitude': punchInLongitude,
      'punchOutLatitude': punchOutLatitude,
      'punchOutLongitude': punchOutLongitude,
      'status': status,
      'hoursWorked': hoursWorked,
    };
  }

  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id'],
      employeeId: map['employeeId'],
      employeeName: map['employeeName'],
      punchInTime: DateTime.parse(map['punchInTime']),
      punchOutTime: map['punchOutTime'] != null 
          ? DateTime.parse(map['punchOutTime']) 
          : null,
      punchInPhoto: map['punchInPhoto'],
      punchOutPhoto: map['punchOutPhoto'],
      punchInLocation: map['punchInLocation'],
      punchOutLocation: map['punchOutLocation'],
      punchInLatitude: map['punchInLatitude'],
      punchInLongitude: map['punchInLongitude'],
      punchOutLatitude: map['punchOutLatitude'],
      punchOutLongitude: map['punchOutLongitude'],
      status: map['status'],
      hoursWorked: map['hoursWorked'],
    );
  }
}
