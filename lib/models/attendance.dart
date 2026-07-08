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
    // Normalize IDs
    final id = map['id'] ?? map['_id'] ?? '';

    // Times
    final String punchInStr = map['punchInTime'] ?? map['punchIn'] ?? '';
    final String? punchOutStr = map['punchOutTime'] ?? map['punchOut'];

    // Photos (could be local path or remote URL)
    final String punchInPhoto = map['punchInPhoto'] ?? map['inPhoto'] ?? '';
    final String? punchOutPhoto = map['punchOutPhoto'] ?? map['outPhoto'];

    // Locations may be nested objects {latitude, longitude, address} or flat strings
    String punchInLocationText = '';
    double? pinLat;
    double? pinLon;
    final punchInLoc = map['punchInLocation'];
    if (punchInLoc is Map) {
      punchInLocationText = punchInLoc['address'] ?? '';
      final lat = punchInLoc['latitude'];
      final lon = punchInLoc['longitude'];
      pinLat = lat is num ? lat.toDouble() : null;
      pinLon = lon is num ? lon.toDouble() : null;
    } else if (punchInLoc is String) {
      punchInLocationText = punchInLoc;
    }

    String? punchOutLocationText;
    double? poutLat;
    double? poutLon;
    final punchOutLoc = map['punchOutLocation'];
    if (punchOutLoc is Map) {
      punchOutLocationText = punchOutLoc['address'];
      final lat = punchOutLoc['latitude'];
      final lon = punchOutLoc['longitude'];
      poutLat = lat is num ? lat.toDouble() : null;
      poutLon = lon is num ? lon.toDouble() : null;
    } else if (punchOutLoc is String) {
      punchOutLocationText = punchOutLoc;
    }

    // Hours worked may come as 'hoursWorked' or 'workHours'
    double? hoursWorked;
    final hw = map['hoursWorked'] ?? map['workHours'];
    if (hw is num) hoursWorked = hw.toDouble();

    return Attendance(
      id: id,
      employeeId: map['employeeId'] ?? '',
      employeeName: map['employeeName'] ?? map['name'] ?? '',
      punchInTime: punchInStr.isNotEmpty ? DateTime.parse(punchInStr) : DateTime.now(),
      punchOutTime: punchOutStr != null && punchOutStr.toString().isNotEmpty
          ? DateTime.parse(punchOutStr)
          : null,
      punchInPhoto: punchInPhoto,
      punchOutPhoto: punchOutPhoto,
      punchInLocation: punchInLocationText,
      punchOutLocation: punchOutLocationText,
      punchInLatitude: map['punchInLatitude'] ?? pinLat,
      punchInLongitude: map['punchInLongitude'] ?? pinLon,
      punchOutLatitude: map['punchOutLatitude'] ?? poutLat,
      punchOutLongitude: map['punchOutLongitude'] ?? poutLon,
      status: map['status'] ?? 'present',
      hoursWorked: hoursWorked,
    );
  }
}
