// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:intl/intl.dart';
// import '../../providers/attendance_provider.dart';
// import '../../models/attendance.dart';
// import '../../widgets/camera_capture_widget.dart';
// import '../../widgets/location_widget.dart';
// import '../../theme/app_theme.dart';

// class PunchOutScreen extends StatefulWidget {
//   final Attendance attendance;

//   const PunchOutScreen({
//     super.key,
//     required this.attendance,
//   });

//   @override
//   State<PunchOutScreen> createState() => _PunchOutScreenState();
// }

// class _PunchOutScreenState extends State<PunchOutScreen> {
//   String? _photoPath;
//   Map<String, dynamic>? _locationData;
//   bool _isSubmitting = false;

//   @override
//   Widget build(BuildContext context) {
//     final canSubmit = _photoPath != null && _locationData != null;

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Punch Out'),
//         backgroundColor: AppTheme.backgroundColor,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             // Work Summary
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Today\'s Work Summary',
//                       style: Theme.of(context).textTheme.titleLarge,
//                     ),
//                     const SizedBox(height: 16),
//                     _buildSummaryRow(
//                       'Punch In Time',
//                       DateFormat('hh:mm a').format(widget.attendance.punchInTime),
//                     ),
//                     const SizedBox(height: 8),
//                     _buildSummaryRow(
//                       'Current Time',
//                       DateFormat('hh:mm a').format(DateTime.now()),
//                     ),
//                     const SizedBox(height: 8),
//                     _buildSummaryRow(
//                       'Hours Worked',
//                       _calculateHours(),
//                       isHighlight: true,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 24),

//             // Instructions
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(8),
//                           decoration: BoxDecoration(
//                             color: AppTheme.primaryColor.withOpacity(0.2),
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: const Icon(
//                             Icons.info_outline,
//                             color: AppTheme.primaryColor,
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Text(
//                           'Punch Out Requirements',
//                           style: Theme.of(context).textTheme.titleLarge,
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 16),
//                     _buildRequirement(
//                       '1. Take a clear selfie for verification',
//                       _photoPath != null,
//                     ),
//                     const SizedBox(height: 8),
//                     _buildRequirement(
//                       '2. Allow location access for attendance tracking',
//                       _locationData != null,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 24),

//             // Camera Capture
//             CameraCaptureWidget(
//               onPhotoTaken: (path) {
//                 setState(() => _photoPath = path);
//               },
//             ),
//             const SizedBox(height: 24),

//             // Location
//             LocationWidget(
//               onLocationObtained: (data) {
//                 setState(() => _locationData = data);
//               },
//             ),
//             const SizedBox(height: 32),

//             // Submit Button
//             SizedBox(
//               height: 56,
//               child: ElevatedButton(
//                 onPressed: canSubmit && !_isSubmitting ? _handlePunchOut : null,
//                 child: _isSubmitting
//                     ? const SizedBox(
//                         width: 24,
//                         height: 24,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           valueColor: AlwaysStoppedAnimation<Color>(
//                             AppTheme.backgroundColor,
//                           ),
//                         ),
//                       )
//                     : const Text('Confirm Punch Out'),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSummaryRow(String label, String value, {bool isHighlight = false}) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           label,
//           style: Theme.of(context).textTheme.bodyMedium,
//         ),
//         Text(
//           value,
//           style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                 color: isHighlight ? AppTheme.primaryColor : AppTheme.textPrimary,
//                 fontWeight: isHighlight ? FontWeight.bold : FontWeight.w600,
//               ),
//         ),
//       ],
//     );
//   }

//   Widget _buildRequirement(String text, bool isCompleted) {
//     return Row(
//       children: [
//         Icon(
//           isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
//           color: isCompleted ? AppTheme.accentGreen : AppTheme.textSecondary,
//           size: 20,
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Text(
//             text,
//             style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                   color: isCompleted ? AppTheme.textPrimary : AppTheme.textSecondary,
//                 ),
//           ),
//         ),
//       ],
//     );
//   }

//   String _calculateHours() {
//     final duration = DateTime.now().difference(widget.attendance.punchInTime);
//     final hours = duration.inHours;
//     final minutes = duration.inMinutes.remainder(60);
//     return '${hours}h ${minutes}m';
//   }

//   double _calculateHoursDecimal() {
//     final duration = DateTime.now().difference(widget.attendance.punchInTime);
//     return duration.inMinutes / 60.0;
//   }

//   Future<void> _handlePunchOut() async {
//     setState(() => _isSubmitting = true);

//     try {
//       final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);

//       final updatedAttendance = Attendance(
//         id: widget.attendance.id,
//         employeeId: widget.attendance.employeeId,
//         employeeName: widget.attendance.employeeName,
//         punchInTime: widget.attendance.punchInTime,
//         punchOutTime: DateTime.now(),
//         punchInPhoto: widget.attendance.punchInPhoto,
//         punchOutPhoto: _photoPath!,
//         punchInLocation: widget.attendance.punchInLocation,
//         punchOutLocation: _locationData!['address'],
//         punchInLatitude: widget.attendance.punchInLatitude,
//         punchInLongitude: widget.attendance.punchInLongitude,
//         punchOutLatitude: _locationData!['latitude'],
//         punchOutLongitude: _locationData!['longitude'],
//         status: widget.attendance.status,
//         hoursWorked: _calculateHoursDecimal(),
//       );

//       final success = await attendanceProvider.punchOut(updatedAttendance as File);

//       if (success && mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Punched out successfully!'),
//             backgroundColor: AppTheme.accentGreen,
//           ),
//         );
//         Navigator.pop(context, true);
//       } else if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Failed to punch out. Please try again.'),
//             backgroundColor: AppTheme.accentRed,
//           ),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Error: ${e.toString()}'),
//             backgroundColor: AppTheme.accentRed,
//           ),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() => _isSubmitting = false);
//       }
//     }
//   }
// }
