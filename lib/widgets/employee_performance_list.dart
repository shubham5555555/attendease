import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/attendance.dart';
import '../providers/employee_provider.dart';
import '../theme/app_theme.dart';

class EmployeePerformanceList extends StatelessWidget {
  final List<Attendance> attendanceList;

  const EmployeePerformanceList({
    super.key,
    required this.attendanceList,
  });

  List<Map<String, dynamic>> _calculatePerformance(BuildContext context) {
    final employees = Provider.of<EmployeeProvider>(context, listen: false);
    final performanceMap = <String, Map<String, dynamic>>{};
    
    for (var record in attendanceList) {
      if (!performanceMap.containsKey(record.employeeId)) {
        performanceMap[record.employeeId] = {
          'name': record.employeeName,
          'totalDays': 0,
          'onTime': 0,
          'totalHours': 0.0,
        };
      }
      
      performanceMap[record.employeeId]!['totalDays']++;
      if (record.status == 'present') {
        performanceMap[record.employeeId]!['onTime']++;
      }
      if (record.hoursWorked != null) {
        performanceMap[record.employeeId]!['totalHours'] += record.hoursWorked!;
      }
    }
    
    final performanceList = performanceMap.entries.map((entry) {
      final data = entry.value;
      final attendanceRate = (data['onTime'] / data['totalDays'] * 100).toDouble();
      return {
        'name': data['name'],
        'attendanceRate': attendanceRate,
        'totalHours': data['totalHours'],
        'totalDays': data['totalDays'],
      };
    }).toList();
    
    performanceList.sort((a, b) => b['attendanceRate'].compareTo(a['attendanceRate']));
    
    return performanceList.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final performance = _calculatePerformance(context);
    
    if (performance.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text('No performance data available'),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: performance.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final emp = performance[index];
        final rate = emp['attendanceRate'] as double;
        
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          leading: CircleAvatar(
            backgroundColor: AppTheme.primaryColor,
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                color: AppTheme.backgroundColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(
            emp['name'],
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: Text(
            '${emp['totalDays']} days • ${emp['totalHours'].toStringAsFixed(1)} hours',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getRateColor(rate).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${rate.toStringAsFixed(0)}%',
              style: TextStyle(
                color: _getRateColor(rate),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getRateColor(double rate) {
    if (rate >= 90) return AppTheme.accentGreen;
    if (rate >= 75) return AppTheme.primaryColor;
    return AppTheme.accentRed;
  }
}
