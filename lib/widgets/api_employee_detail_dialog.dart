// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:intl/intl.dart';
// import '../models/employee_detail_response.dart';
// import '../providers/employee_provider.dart';
// import '../services/employee_service.dart';
// import '../theme/app_theme.dart';

// class ApiEmployeeDetailDialog extends StatefulWidget {
//   final String employeeId;
//   final String employeeName;

//   const ApiEmployeeDetailDialog({
//     super.key,
//     required this.employeeId,
//     required this.employeeName,
//   });

//   @override
//   State<ApiEmployeeDetailDialog> createState() => _ApiEmployeeDetailDialogState();
// }

// class _ApiEmployeeDetailDialogState extends State<ApiEmployeeDetailDialog> {
//   bool _isLoading = true;
//   String? _error;
//   EmployeeDetail? _employeeDetail;

//   @override
//   void initState() {
//     super.initState();
//     _loadEmployeeDetails();
//   }

//   Future<void> _loadEmployeeDetails() async {
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });

//     try {
//       final response = await EmployeeService.getEmployeeDetails(widget.employeeId);
//       setState(() {
//         _employeeDetail = response.data;
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _error = e.toString();
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _handleDelete() async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete Employee'),
//         content: Text(
//           'Are you sure you want to delete ${widget.employeeName}? This action cannot be undone.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             style: TextButton.styleFrom(
//               foregroundColor: AppTheme.accentRed,
//             ),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );

//     if (confirmed == true && mounted) {
//       final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
//       final success = await employeeProvider.deleteEmployeeViaApi(widget.employeeId);

//       if (success && mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Employee deleted successfully'),
//             backgroundColor: AppTheme.accentGreen,
//           ),
//         );
//         Navigator.pop(context, true);
//       } else if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(employeeProvider.error ?? 'Failed to delete employee'),
//             backgroundColor: AppTheme.accentRed,
//           ),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       child: Container(
//         constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
//         child: Column(
//           children: [
//             // Header
//             Container(
//               padding: const EdgeInsets.all(24),
//               decoration: const BoxDecoration(
//                 color: AppTheme.surfaceColor,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//               ),
//               child: Row(
//                 children: [
//                   CircleAvatar(
//                     radius: 32,
//                     backgroundColor: AppTheme.primaryColor,
//                     child: _employeeDetail?.profileImageUrl != null
//                         ? ClipOval(
//                             child: Image.network(
//                               _employeeDetail!.profileImageUrl!,
//                               fit: BoxFit.cover,
//                               width: 64,
//                               height: 64,
//                               errorBuilder: (context, error, stackTrace) =>
//                                   Text(
//                                     widget.employeeName[0].toUpperCase(),
//                                     style: const TextStyle(
//                                       fontSize: 28,
//                                       fontWeight: FontWeight.bold,
//                                       color: AppTheme.backgroundColor,
//                                     ),
//                                   ),
//                             ),
//                           )
//                         : Text(
//                             widget.employeeName[0].toUpperCase(),
//                             style: const TextStyle(
//                               fontSize: 28,
//                               fontWeight: FontWeight.bold,
//                               color: AppTheme.backgroundColor,
//                             ),
//                           ),
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             Expanded(
//                               child: Text(
//                                 _employeeDetail?.name ?? widget.employeeName,
//                                 style: Theme.of(context).textTheme.headlineMedium,
//                               ),
//                             ),
//                             if (_employeeDetail != null)
//                               Container(
//                                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//                                 decoration: BoxDecoration(
//                                   color: _getStatusColor(_employeeDetail!.status),
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 child: Text(
//                                   _employeeDetail!.status.toUpperCase(),
//                                   style: const TextStyle(
//                                     fontSize: 10,
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                               ),
//                           ],
//                         ),
//                         Text(
//                           _employeeDetail?.position ?? 'Employee',
//                           style: Theme.of(context).textTheme.bodyMedium,
//                         ),
//                       ],
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.close),
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                 ],
//               ),
//             ),

//             // Content
//             Expanded(
//               child: _isLoading
//                   ? const Center(child: CircularProgressIndicator())
//                   : _error != null
//                       ? Center(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               const Icon(
//                                 Icons.error_outline,
//                                 size: 64,
//                                 color: Colors.red,
//                               ),
//                               const SizedBox(height: 16),
//                               Text(
//                                 'Error: $_error',
//                                 textAlign: TextAlign.center,
//                                 style: const TextStyle(color: Colors.red),
//                               ),
//                               const SizedBox(height: 16),
//                               ElevatedButton(
//                                 onPressed: _loadEmployeeDetails,
//                                 child: const Text('Retry'),
//                               ),
//                             ],
//                           ),
//                         )
//                       : SingleChildScrollView(
//                           padding: const EdgeInsets.all(24),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               // Employee Info
//                               Text(
//                                 'Employee Information',
//                                 style: Theme.of(context).textTheme.titleLarge,
//                               ),
//                               const SizedBox(height: 16),
//                               _buildInfoRow(Icons.email, 'Email', _employeeDetail!.email),
//                               const SizedBox(height: 12),
//                               _buildInfoRow(Icons.badge, 'Employee ID', _employeeDetail!.employeeId),
//                               const SizedBox(height: 12),
//                               _buildInfoRow(
//                                 Icons.business,
//                                 'Department',
//                                 _employeeDetail!.department,
//                               ),
//                               const SizedBox(height: 12),
//                               _buildInfoRow(
//                                 Icons.work,
//                                 'Position',
//                                 _employeeDetail!.position,
//                               ),
//                               const SizedBox(height: 12),
//                               _buildInfoRow(
//                                 Icons.phone,
//                                 'Phone',
//                                 _employeeDetail!.phone,
//                               ),
//                               const SizedBox(height: 12),
//                               _buildInfoRow(
//                                 Icons.calendar_today,
//                                 'Joined',
//                                 DateFormat('MMM d, y').format(_employeeDetail!.joinDate),
//                               ),
//                               const SizedBox(height: 24),

//                               // Attendance Stats
//                               Text(
//                                 'Attendance Statistics',
//                                 style: Theme.of(context).textTheme.titleLarge,
//                               ),
//                               const SizedBox(height: 16),
//                               if (_employeeDetail!.stats.totalDays == 0)
//                                 const Center(
//                                   child: Padding(
//                                     padding: EdgeInsets.all(20),
//                                     child: Text('No attendance records yet'),
//                                   ),
//                                 )
//                               else ...[
//                                 Row(
//                                   children: [
//                                     Expanded(
//                                       child: _buildStatCard(
//                                         'Total Days',
//                                         _employeeDetail!.stats.totalDays.toString(),
//                                         Icons.calendar_today,
//                                         AppTheme.accentBlue,
//                                       ),
//                                     ),
//                                     const SizedBox(width: 12),
//                                     Expanded(
//                                       child: _buildStatCard(
//                                         'Present',
//                                         _employeeDetail!.stats.presentDays.toString(),
//                                         Icons.check_circle,
//                                         AppTheme.accentGreen,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 12),
//                                 Row(
//                                   children: [
//                                     Expanded(
//                                       child: _buildStatCard(
//                                         'Late',
//                                         _employeeDetail!.stats.lateDays.toString(),
//                                         Icons.schedule,
//                                         AppTheme.primaryColor,
//                                       ),
//                                     ),
//                                     const SizedBox(width: 12),
//                                     Expanded(
//                                       child: _buildStatCard(
//                                         'Attendance Rate',
//                                         '${_employeeDetail!.stats.attendanceRate.toStringAsFixed(1)}%',
//                                         Icons.insights,
//                                         AppTheme.accentBlue,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 12),
//                                 _buildStatCard(
//                                   'Absent',
//                                   _employeeDetail!.stats.absentDays.toString(),
//                                   Icons.cancel,
//                                   AppTheme.accentRed,
//                                 ),
//                               ],
//                             ],
//                           ),
//                         ),
//             ),

//             // Actions
//             if (!_isLoading && _error == null)
//               Container(
//                 padding: const EdgeInsets.all(24),
//                 decoration: const BoxDecoration(
//                   color: AppTheme.surfaceColor,
//                   borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
//                 ),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: OutlinedButton.icon(
//                         onPressed: _handleDelete,
//                         icon: const Icon(Icons.delete),
//                         label: const Text('Delete'),
//                         style: OutlinedButton.styleFrom(
//                           foregroundColor: AppTheme.accentRed,
//                           side: const BorderSide(color: AppTheme.accentRed),
//                           padding: const EdgeInsets.symmetric(vertical: 16),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: ElevatedButton.icon(
//                         onPressed: () {
//                           // TODO: Implement edit functionality for API employees
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text('Edit functionality coming soon'),
//                             ),
//                           );
//                         },
//                         icon: const Icon(Icons.edit),
//                         label: const Text('Edit'),
//                         style: ElevatedButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(vertical: 16),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Row(
//       children: [
//         Icon(icon, size: 20, color: AppTheme.primaryColor),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                       fontSize: 12,
//                     ),
//               ),
//               Text(
//                 value,
//                 style: Theme.of(context).textTheme.titleMedium,
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildStatCard(String label, String value, IconData icon, Color color) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppTheme.surfaceColor,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         children: [
//           Icon(icon, color: color, size: 24),
//           const SizedBox(height: 8),
//           Text(
//             value,
//             style: Theme.of(context).textTheme.headlineMedium?.copyWith(
//                   color: color,
//                   fontWeight: FontWeight.bold,
//                 ),
//           ),
//           Text(
//             label,
//             style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                   fontSize: 12,
//                 ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'active':
//         return Colors.green;
//       case 'inactive':
//         return Colors.grey;
//       case 'suspended':
//         return Colors.orange;
//       default:
//         return Colors.blue;
//     }
//   }
// }


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/employee_detail_response.dart';
import '../providers/employee_provider.dart';
import '../services/employee_service.dart';
import '../theme/app_theme.dart';
import 'edit_api_employee_dialog.dart';

class ApiEmployeeDetailDialog extends StatefulWidget {
  final String employeeId;
  final String employeeName;

  const ApiEmployeeDetailDialog({
    super.key,
    required this.employeeId,
    required this.employeeName,
  });

  @override
  State<ApiEmployeeDetailDialog> createState() =>
      _ApiEmployeeDetailDialogState();
}

class _ApiEmployeeDetailDialogState extends State<ApiEmployeeDetailDialog> {
  bool _isLoading = true;
  String? _error;
  EmployeeDetail? _employeeDetail;

  @override
  void initState() {
    super.initState();
    _loadEmployeeDetails();
  }

  Future<void> _loadEmployeeDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response =
          await EmployeeService.getEmployeeDetails(widget.employeeId);
      setState(() {
        _employeeDetail = response.data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _handleDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Employee'),
        content: Text(
          'Are you sure you want to delete ${widget.employeeName}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.accentRed,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final employeeProvider =
          Provider.of<EmployeeProvider>(context, listen: false);
      final success =
          await employeeProvider.deleteEmployeeViaApi(widget.employeeId);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Employee deleted successfully'),
            backgroundColor: AppTheme.accentGreen,
          ),
        );
        Navigator.pop(context, true);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                employeeProvider.error ?? 'Failed to delete employee'),
            backgroundColor: AppTheme.accentRed,
          ),
        );
      }
    }
  }

  Future<void> _handleEdit() async {
    if (_employeeDetail == null) return;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => EditApiEmployeeDialog(
        employee: _employeeDetail!,
      ),
    );

    // If employee was updated, reload the details
    if (result == true && mounted) {
      await _loadEmployeeDetails();
      // Notify parent to refresh list
      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      backgroundColor: AppTheme.backgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Column(
          children: [
            // ==== HEADER ====
            Stack(
              children: [
                // Header background and content
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.fromLTRB(24, 40, 24, 24), // top padding
                  decoration: const BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor:
                            AppTheme.primaryColor.withOpacity(0.1),
                        child: _employeeDetail?.profileImageUrl != null
                            ? ClipOval(
                                child: Image.network(
                                  _employeeDetail!.profileImageUrl!,
                                  fit: BoxFit.cover,
                                  width: 64,
                                  height: 64,
                                  errorBuilder:
                                      (context, error, stackTrace) => Text(
                                    widget.employeeName[0].toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                ),
                              )
                            : Text(
                                widget.employeeName[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    _employeeDetail?.name ??
                                        widget.employeeName,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                            fontWeight: FontWeight.bold),
                                  ),
                                ),
                                if (_employeeDetail != null)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(
                                            _employeeDetail!.status),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        _employeeDetail!.status.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _employeeDetail?.position ?? 'Employee',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: Colors.grey[700]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Close button - top-right floating
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      // color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 3,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.close,
                          color: Colors.grey, size: 20),
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ],
            ),

            // ==== CONTENT ====
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? _buildErrorState()
                      : _buildEmployeeDetailContent(context),
            ),

            // ==== ACTION BUTTONS ====
            if (!_isLoading && _error == null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _handleDelete,
                        icon: const Icon(Icons.delete),
                        label: const Text('Delete'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.accentRed,
                          side: const BorderSide(color: AppTheme.accentRed),
                          padding:
                              const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _handleEdit,
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          padding:
                              const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // --- Reusable sections ---
  Widget _buildErrorState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error: $_error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadEmployeeDetails,
              child: const Text('Retry'),
            ),
          ],
        ),
      );

  Widget _buildEmployeeDetailContent(BuildContext context) =>
      SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Employee Information',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            _buildInfoRow(Icons.email, 'Email', _employeeDetail!.email),
            _buildInfoRow(
                Icons.badge, 'Employee ID', _employeeDetail!.employeeId),
            _buildInfoRow(Icons.business, 'Department',
                _employeeDetail!.department),
            _buildInfoRow(
                Icons.work, 'Position', _employeeDetail!.position),
            _buildInfoRow(
                Icons.phone, 'Phone', _employeeDetail!.phone),
            _buildInfoRow(
              Icons.calendar_today,
              'Joined',
              DateFormat('MMM d, y').format(_employeeDetail!.joinDate),
            ),
            const SizedBox(height: 24),
            Text('Attendance Statistics',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            if (_employeeDetail!.stats.totalDays == 0)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No attendance records yet'),
                ),
              )
            else
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                            'Total Days',
                            _employeeDetail!.stats.totalDays.toString(),
                            Icons.calendar_today,
                            AppTheme.accentBlue),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                            'Present',
                            _employeeDetail!.stats.presentDays.toString(),
                            Icons.check_circle,
                            AppTheme.accentGreen),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                            'Late',
                            _employeeDetail!.stats.lateDays.toString(),
                            Icons.schedule,
                            AppTheme.primaryColor),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                            'Attendance Rate',
                            '${_employeeDetail!.stats.attendanceRate.toStringAsFixed(1)}%',
                            Icons.insights,
                            AppTheme.accentBlue),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildStatCard(
                      'Absent',
                      _employeeDetail!.stats.absentDays.toString(),
                      Icons.cancel,
                      AppTheme.accentRed),
                ],
              ),
          ],
        ),
      );

  Widget _buildInfoRow(IconData icon, String label, String value) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.grey[700])),
                  const SizedBox(height: 2),
                  Text(value,
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _buildStatCard(
          String label, String value, IconData icon, Color color) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    )),
            Text(label,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontSize: 12),
                textAlign: TextAlign.center),
          ],
        ),
      );

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.grey;
      case 'suspended':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }
}
