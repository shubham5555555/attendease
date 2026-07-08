import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/attendance.dart';
import '../theme/app_theme.dart';

class TodayStatusCard extends StatelessWidget {
  final Attendance attendance;

  const TodayStatusCard({
    super.key,
    required this.attendance,
  });

  @override
  Widget build(BuildContext context) {
    final hasPunchedOut = attendance.punchOutTime != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getStatusIcon(),
                    color: _getStatusColor(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Today\'s Attendance',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        _getStatusText(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: _getStatusColor(),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Punch In Details
            _buildDetailSection(
              context,
              'Punch In',
              attendance.punchInTime,
              attendance.punchInPhoto,
              attendance.punchInLocation,
            ),
            
            if (hasPunchedOut) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              
              // Punch Out Details
              _buildDetailSection(
                context,
                'Punch Out',
                attendance.punchOutTime!,
                attendance.punchOutPhoto ?? '',
                attendance.punchOutLocation ?? '',
              ),
              
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              
              // Hours Worked
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Hours Worked',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '${attendance.hoursWorked?.toStringAsFixed(2)} hrs',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailSection(
    BuildContext context,
    String title,
    DateTime time,
    String photoPath,
    String location,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: _buildPhoto(photoPath),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 16,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('hh:mm a').format(time),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location,
                          style: Theme.of(context).textTheme.bodyMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPhoto(String photoPath) {
    final isUrl = photoPath.startsWith('http://') || photoPath.startsWith('https://');
    final double size = 80;
    if (isUrl) {
      return Image.network(
        photoPath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _photoFallback(size),
      );
    }
    if (photoPath.isNotEmpty && File(photoPath).existsSync()) {
      return Image.file(
        File(photoPath),
        width: size,
        height: size,
        fit: BoxFit.cover,
      );
    }
    return _photoFallback(size);
  }

  Widget _photoFallback(double size) {
    return Container(
      width: size,
      height: size,
      color: AppTheme.surfaceColor,
      child: const Icon(Icons.image, color: AppTheme.textSecondary),
    );
  }

  Color _getStatusColor() {
    switch (attendance.status) {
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
    switch (attendance.status) {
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
    switch (attendance.status) {
      case 'present':
        return 'On Time';
      case 'late':
        return 'Late Arrival';
      case 'absent':
        return 'Absent';
      default:
        return 'Unknown';
    }
  }
}
