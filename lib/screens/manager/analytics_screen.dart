import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/analytics_provider.dart';
import '../../providers/attendance_provider.dart';
import '../../services/analytics_service.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAnalytics();
    });
  }

  Future<void> _loadAnalytics() async {
    final analyticsProvider = Provider.of<AnalyticsProvider>(context, listen: false);
    
    switch (_selectedPeriod) {
      case 'This Week':
        final weekDates = AnalyticsService.getCurrentWeek();
        await analyticsProvider.fetchWeeklyAnalytics(
          startDate: weekDates['start']!,
          endDate: weekDates['end']!,
        );
        break;
      case 'This Month':
        final month = AnalyticsService.getCurrentMonth();
        await analyticsProvider.fetchMonthlyAnalytics(month: month);
        break;
      case 'This Year':
        final year = AnalyticsService.getCurrentYear();
        await analyticsProvider.fetchYearlyAnalytics(year: year);
        break;
    }
  }

  Map<String, dynamic> _calculateAnalytics(AnalyticsProvider analytics) {
    final stats = analytics.getSummaryStats(_selectedPeriod);
    
    return {
      'totalRecords': stats['totalRecords'],
      'onTime': stats['totalPresent'],
      'late': stats['totalLate'],
      'totalHours': 0.0, // Not provided by API yet
      'attendanceRate': stats['averageRate'],
    };
  }

  @override
  Widget build(BuildContext context) {
    final analyticsProvider = Provider.of<AnalyticsProvider>(context);
    final attendance = Provider.of<AttendanceProvider>(context);
    final analytics = _calculateAnalytics(analyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: AppTheme.backgroundColor,
      ),
      body: analyticsProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : analyticsProvider.error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        'Error: ${analyticsProvider.error}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadAnalytics,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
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
                  _loadAnalytics();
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
