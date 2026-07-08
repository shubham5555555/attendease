import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/attendance.dart';
import '../theme/app_theme.dart';

class AttendanceReportTable extends StatelessWidget {
  final List<Attendance> records;

  const AttendanceReportTable({
    super.key,
    required this.records,
  });

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(
                Icons.inbox,
                size: 64,
                color: AppTheme.textSecondary.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'No records found',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Try adjusting your filters',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: records.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final record = records[index];
        return _AttendanceRecordTile(record: record);
      },
    );
  }
}

class _AttendanceRecordTile extends StatelessWidget {
  final Attendance record;

  const _AttendanceRecordTile({required this.record});

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      leading: CircleAvatar(
        backgroundColor: _getStatusColor().withOpacity(0.2),
        child: Icon(
          _getStatusIcon(),
          color: _getStatusColor(),
          size: 20,
        ),
      ),
      title: Text(
        record.employeeName,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: Text(
        DateFormat('EEEE, MMM d, y').format(record.punchInTime),
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _getStatusColor().withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          _getStatusText(),
          style: TextStyle(
            color: _getStatusColor(),
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Punch In/Out Times
              Row(
                children: [
                  Expanded(
                    child: _buildDetailCard(
                      context,
                      'Punch In',
                      DateFormat('hh:mm a').format(record.punchInTime),
                      Icons.login,
                      AppTheme.accentGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDetailCard(
                      context,
                      'Punch Out',
                      record.punchOutTime != null
                          ? DateFormat('hh:mm a').format(record.punchOutTime!)
                          : 'Not yet',
                      Icons.logout,
                      record.punchOutTime != null
                          ? AppTheme.accentRed
                          : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Hours Worked
              if (record.hoursWorked != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.access_time,
                        color: AppTheme.primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Hours Worked: ',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        '${record.hoursWorked!.toStringAsFixed(2)} hrs',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              
              // Photos
              Row(
                children: [
                  if (record.punchInPhoto.isNotEmpty)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Punch In Photo',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _buildPhotoWidget(record.punchInPhoto, height: 120),
                          ),
                        ],
                      ),
                    ),
                  if (record.punchInPhoto.isNotEmpty &&
                      record.punchOutPhoto != null)
                    const SizedBox(width: 12),
                  if (record.punchOutPhoto != null)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Punch Out Photo',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _buildPhotoWidget(record.punchOutPhoto!, height: 120),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Locations
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: AppTheme.accentGreen,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Punch In: ${record.punchInLocation}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    if (record.punchOutLocation != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 16,
                            color: AppTheme.accentRed,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Punch Out: ${record.punchOutLocation}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  // Build a photo widget that supports both remote URLs and local file paths.
  Widget _buildPhotoWidget(String photoPath, {double? height}) {
    final double h = height ?? 120;
    final isUrl = photoPath.startsWith('http://') || photoPath.startsWith('https://');
    if (isUrl) {
      return Image.network(
        photoPath,
        height: h,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _photoFallback(h),
      );
    }

    if (photoPath.isNotEmpty && File(photoPath).existsSync()) {
      return Image.file(
        File(photoPath),
        height: h,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }

    return _photoFallback(h);
  }

  Widget _photoFallback(double height) {
    return Container(
      height: height,
      width: double.infinity,
      color: AppTheme.surfaceColor,
      child: const Icon(Icons.image, color: AppTheme.textSecondary),
    );
  }

  Color _getStatusColor() {
    switch (record.status) {
      case 'present':
        return AppTheme.accentGreen;
      case 'late':
        return AppTheme.primaryColor;
      case 'absent':
        return AppTheme.accentRed;
      default:
        return AppTheme.textSecondary;
    }
  }

  IconData _getStatusIcon() {
    switch (record.status) {
      case 'present':
        return Icons.check_circle;
      case 'late':
        return Icons.schedule;
      case 'absent':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  String _getStatusText() {
    switch (record.status) {
      case 'present':
        return 'On Time';
      case 'late':
        return 'Late';
      case 'absent':
        return 'Absent';
      default:
        return 'Unknown';
    }
  }
}
