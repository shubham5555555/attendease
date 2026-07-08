import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../models/attendance.dart';
import '../providers/employee_provider.dart';
import '../theme/app_theme.dart';

class DepartmentChart extends StatelessWidget {
  final List<Attendance> attendanceList;

  const DepartmentChart({
    super.key,
    required this.attendanceList,
  });

  Map<String, int> _getDepartmentData(BuildContext context) {
    final employees = Provider.of<EmployeeProvider>(context, listen: false);
    final deptData = <String, int>{};
    
    // Handle empty employee list
    if (employees.employees.isEmpty) {
      return deptData;
    }
    
    for (var record in attendanceList) {
      final employee = employees.employees.firstWhere(
        (e) => e.id == record.employeeId,
        orElse: () => employees.employees.first,
      );
      
      final dept = employee.department ?? 'Other';
      deptData[dept] = (deptData[dept] ?? 0) + 1;
    }
    
    return deptData;
  }

  @override
  Widget build(BuildContext context) {
    final deptData = _getDepartmentData(context);
    
    if (deptData.isEmpty) {
      return const Center(
        child: Text('No data available'),
      );
    }

    final colors = [
      AppTheme.primaryColor,
      AppTheme.accentBlue,
      AppTheme.accentGreen,
      AppTheme.accentRed,
    ];

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: deptData.entries.toList().asMap().entries.map((entry) {
                final index = entry.key;
                final dept = entry.value;
                final total = deptData.values.reduce((a, b) => a + b);
                final percentage = (dept.value / total * 100).toStringAsFixed(1);
                
                return PieChartSectionData(
                  color: colors[index % colors.length],
                  value: dept.value.toDouble(),
                  title: '$percentage%',
                  radius: 50,
                  titleStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.backgroundColor,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: deptData.entries.toList().asMap().entries.map((entry) {
              final index = entry.key;
              final dept = entry.value;
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: colors[index % colors.length],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        dept.key,
                        style: Theme.of(context).textTheme.bodyMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
