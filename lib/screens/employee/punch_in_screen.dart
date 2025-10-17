// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:uuid/uuid.dart';
// import '../../providers/auth_provider.dart';
// import '../../providers/attendance_provider.dart';
// import '../../models/attendance.dart';
// import '../../widgets/camera_capture_widget.dart';
// import '../../widgets/location_widget.dart';
// import '../../services/location_service.dart';
// import '../../theme/app_theme.dart';

// class PunchInScreen extends StatefulWidget {
//   const PunchInScreen({super.key});

//   @override
//   State<PunchInScreen> createState() => _PunchInScreenState();
// }

// class _PunchInScreenState extends State<PunchInScreen> {
//   String? _photoPath;
//   Map<String, dynamic>? _locationData;
//   bool _isSubmitting = false;

//   @override
//   Widget build(BuildContext context) {
//     final canSubmit = _photoPath != null && _locationData != null;

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Punch In'),
//         backgroundColor: AppTheme.backgroundColor,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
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
//                           'Punch In Requirements',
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
//                 onPressed: canSubmit && !_isSubmitting ? _handlePunchIn : null,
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
//                     : const Text('Confirm Punch In'),
//               ),
//             ),
//           ],
//         ),
//       ),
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

//   Future<void> _handlePunchIn() async {
//     setState(() => _isSubmitting = true);

//     try {
//       final auth = Provider.of<AuthProvider>(context, listen: false);
//       final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
//       final user = auth.currentUser!;

//       final attendance = Attendance(
//         id: const Uuid().v4(),
//         employeeId: user.id,
//         employeeName: user.name,
//         punchInTime: DateTime.now(),
//         punchInPhoto: _photoPath!,
//         punchInLocation: _locationData!['address'],
//         punchInLatitude: _locationData!['latitude'],
//         punchInLongitude: _locationData!['longitude'],
//         status: _getStatus(),
//       );

//       final success = await attendanceProvider.punchIn(attendance);

//       if (success && mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Punched in successfully!'),
//             backgroundColor: AppTheme.accentGreen,
//           ),
//         );
//         Navigator.pop(context, true);
//       } else if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Failed to punch in. Please try again.'),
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

//   String _getStatus() {
//     final now = DateTime.now();
//     final hour = now.hour;
//     final minute = now.minute;

//     // Consider late if after 9:15 AM
//     if (hour > 9 || (hour == 9 && minute > 15)) {
//       return 'late';
//     }
//     return 'present';
//   }
// }
