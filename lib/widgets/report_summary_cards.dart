import 'package:flutter/material.dart';
import '../models/attendance.dart';
import '../widgets/stats_card.dart';
import '../theme/app_theme.dart';

class ReportSummaryCards extends StatelessWidget {
  final List<Attendance> records;
  final int totalEmployees;

  const ReportSummaryCards({
    super.key,
    required this.records,
    required this.totalEmployees,
  });

  @override
  Widget build(BuildContext context) {
    final present = records.where((r) => r.status == 'present').length;
    final late = records.where((r) => r.status == 'late').length;
    final totalHours = records
        .where((r) => r.hoursWorked != null)
        .fold<double>(0, (sum, r) => sum + r.hoursWorked!);
    final avgHours = records.isNotEmpty ? totalHours / records.length : 0.0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatsCard(
                title: 'Total Records',
                value: records.length.toString(),
                icon: Icons.assignment,
                color: AppTheme.accentBlue,
                subtitle: 'Attendance entries',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatsCard(
                title: 'On Time',
                value: present.toString(),
                icon: Icons.check_circle,
                color: AppTheme.accentGreen,
                subtitle: 'Punctual arrivals',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatsCard(
                title: 'Late',
                value: late.toString(),
                icon: Icons.schedule,
                color: AppTheme.primaryColor,
                subtitle: 'Late check-ins',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatsCard(
                title: 'Avg Hours',
                value: avgHours.toStringAsFixed(1),
                icon: Icons.access_time,
                color: AppTheme.accentBlue,
                subtitle: 'Per employee',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
