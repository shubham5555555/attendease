import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/employee_provider.dart';
import '../../widgets/stats_card.dart';
import '../../widgets/department_chart.dart';
import '../../widgets/employee_performance_list.dart';
import '../../theme/app_theme.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedPeriod = 'This Month';

  Map<String, dynamic> _calculateAnalytics(AttendanceProvider attendance, EmployeeProvider employees) {
    final now = DateTime.now();
    DateTime startDate;
    
    switch (_selectedPeriod) {
      case 'This Week':
        startDate = now.subtract(Duration(days: now.weekday - 1));
        break;
      case 'This Month':
        startDate = DateTime(now.year, now.month, 1);
        break;
      case 'This Year':
        startDate = DateTime(now.year, 1, 1);
        break;
      default:
        startDate = DateTime(now.year, now.month, 1);
    }
    
    final periodRecords = attendance.attendanceList.where((record) {
      return record.punchInTime.isAfter(startDate);
    }).toList();
    
    final totalRecords = periodRecords.length;
    final onTime = periodRecords.where((r) => r.status == 'present').length;
    final late = periodRecords.where((r) => r.status == 'late').length;
    
    final totalHours = periodRecords
        .where((r) => r.hoursWorked != null)
        .fold<double>(0, (sum, r) => sum + r.hoursWorked!);
    
    final attendanceRate = employees.employees.isNotEmpty
        ? (totalRecords / (employees.employees.length * _getWorkingDays(startDate, now))) * 100
        : 0.0;
    
    return {
      'totalRecords': totalRecords,
      'onTime': onTime,
      'late': late,
      'totalHours': totalHours,
      'attendanceRate': attendanceRate.clamp(0, 100),
    };
  }

  int _getWorkingDays(DateTime start, DateTime end) {
    int days = 0;
    for (var date = start; date.isBefore(end); date = date.add(const Duration(days: 1))) {
      if (date.weekday != DateTime.saturday && date.weekday != DateTime.sunday) {
        days++;
      }
    }
    return days > 0 ? days : 1;
  }

  @override
  Widget build(BuildContext context) {
    final attendance = Provider.of<AttendanceProvider>(context);
    final employees = Provider.of<EmployeeProvider>(context);
    final analytics = _calculateAnalytics(attendance, employees);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: AppTheme.backgroundColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period Selector
           // Period Selector
Card(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Period:',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'This Week',
                    label: Text(
                      'Week',
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                    ),
                  ),
                  ButtonSegment(
                    value: 'This Month',
                    label: Text(
                      'Month',
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                    ),
                  ),
                  ButtonSegment(
                    value: 'This Year',
                    label: Text(
                      'Year',
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                    ),
                  ),
                ],
                selected: {_selectedPeriod},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _selectedPeriod = newSelection.first;
                  });
                },
                showSelectedIcon: false,
                style: ButtonStyle(
                  padding: MaterialStateProperty.all<EdgeInsets>(
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  ),
                  minimumSize: MaterialStateProperty.all<Size>(
                    const Size(0, 36), // keep compact height
                  ),
                  backgroundColor: MaterialStateProperty.resolveWith((states) {
                    if (states.contains(MaterialState.selected)) {
                      return AppTheme.primaryColor;
                    }
                    return AppTheme.surfaceColor;
                  }),
                  foregroundColor: MaterialStateProperty.resolveWith((states) {
                    if (states.contains(MaterialState.selected)) {
                      return AppTheme.backgroundColor;
                    }
                    return AppTheme.textPrimary;
                  }),
                  textStyle: MaterialStateProperty.all<TextStyle>(
                    const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  ),
),

            const SizedBox(height: 24),

            // Analytics Stats
            Row(
              children: [
                Expanded(
                  child: StatsCard(
                    title: 'Attendance Rate',
                    value: '${analytics['attendanceRate'].toStringAsFixed(1)}%',
                    icon: Icons.trending_up,
                    color: AppTheme.accentGreen,
                    subtitle: _selectedPeriod,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatsCard(
                    title: 'Total Hours',
                    value: analytics['totalHours'].toStringAsFixed(0),
                    icon: Icons.access_time,
                    color: AppTheme.accentBlue,
                    subtitle: 'Hours worked',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatsCard(
                    title: 'On Time',
                    value: analytics['onTime'].toString(),
                    icon: Icons.check_circle,
                    color: AppTheme.accentGreen,
                    subtitle: 'Punctual arrivals',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatsCard(
                    title: 'Late Arrivals',
                    value: analytics['late'].toString(),
                    icon: Icons.schedule,
                    color: AppTheme.primaryColor,
                    subtitle: 'Late check-ins',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Department Breakdown
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Department Breakdown',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Attendance by department',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 200,
                      child: DepartmentChart(
                        attendanceList: attendance.attendanceList,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Employee Performance
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Employee Performance',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Top performers this period',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    EmployeePerformanceList(
                      attendanceList: attendance.attendanceList,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
