import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/attendance.dart';
import '../theme/app_theme.dart';

class RecentActivityList extends StatelessWidget {
  final List<Attendance> attendanceList;

  const RecentActivityList({
    super.key,
    required this.attendanceList,
  });

  @override
  Widget build(BuildContext context) {
    if (attendanceList.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text('No recent activity'),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: attendanceList.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final record = attendanceList[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          leading: CircleAvatar(
            backgroundColor: _getStatusColor(record.status).withOpacity(0.2),
            child: Icon(
              _getStatusIcon(record.status),
              color: _getStatusColor(record.status),
              size: 20,
            ),
          ),
          title: Text(
            record.employeeName,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: Text(
            '${_getStatusText(record.status)} • ${DateFormat('MMM d, hh:mm a').format(record.punchInTime)}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          trailing: record.hoursWorked != null
              ? Text(
                  '${record.hoursWorked!.toStringAsFixed(1)}h',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.primaryColor,
                      ),
                )
              : null,
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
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

  IconData _getStatusIcon(String status) {
    switch (status) {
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

  String _getStatusText(String status) {
    switch (status) {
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
