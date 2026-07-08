import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/employee_provider.dart';
import '../../widgets/manager_app_bar.dart';
import '../../widgets/stats_card.dart';
import '../../widgets/attendance_chart.dart';
import '../../widgets/recent_activity_list.dart';
import '../../theme/app_theme.dart';
import 'analytics_screen.dart';
import 'employees_screen.dart';
import 'reports_screen.dart';
import 'requests_management_screen.dart';
import 'shift_site_management_screen.dart';

class ManagerDashboard extends StatefulWidget {
  const ManagerDashboard({super.key});

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final attendance = Provider.of<AttendanceProvider>(context, listen: false);
    final employees = Provider.of<EmployeeProvider>(context, listen: false);
    
    await Future.wait([
      attendance.loadAllAttendance(),
      employees.fetchEmployeesFromApi(), // Use API instead of database
    ]);
  }

  Map<String, dynamic> _calculateStats() {
    final attendance = Provider.of<AttendanceProvider>(context, listen: false);
    final employees = Provider.of<EmployeeProvider>(context, listen: false);
    
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    
    final todayRecords = attendance.attendanceList.where((record) {
      return record.punchInTime.isAfter(startOfDay) &&
             record.punchInTime.isBefore(endOfDay);
    }).toList();
    
    final totalEmployees = employees.employees.length;
    final present = todayRecords.where((r) => r.status == 'present').length;
    final late = todayRecords.where((r) => r.status == 'late').length;
    final absent = totalEmployees - todayRecords.length;
    
    final totalHours = todayRecords
        .where((r) => r.hoursWorked != null)
        .fold<double>(0, (sum, r) => sum + r.hoursWorked!);
    final avgHours = todayRecords.isNotEmpty ? totalHours / todayRecords.length : 0.0;
    
    return {
      'present': present,
      'late': late,
      'absent': absent,
      'avgHours': avgHours,
      'totalEmployees': totalEmployees,
    };
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final attendance = Provider.of<AttendanceProvider>(context);
    final employees = Provider.of<EmployeeProvider>(context);
    final user = auth.currentUser!;
    
    final isLoading = attendance.isLoading || employees.isLoading;
    final stats = isLoading ? null : _calculateStats();

    return Scaffold(
      appBar: ManagerAppBar(user: user),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              Text(
                'Welcome back,',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              Text(
                '${user.name}!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
              ),
              const SizedBox(height: 24),

              // Quick Actions
//               Row(
//   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//   children: [
//     Flexible(
//       child: _buildQuickActionCard(
//         context,
//         'Employees',
//         Icons.people,
//         AppTheme.accentBlue,
//         () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) => const EmployeesScreen(),
//             ),
//           );
//         },
//       ),
//     ),
//     const SizedBox(width: 5),
//     Flexible(
//       child: _buildQuickActionCard(
//         context,
//         'Analytics',
        
//         Icons.analytics,
//         AppTheme.primaryColor,
//         () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) => const AnalyticsScreen(),
//             ),
//           );
//         },
//       ),
//     ),
//     const SizedBox(width: 5),
//     Flexible(
//       child: _buildQuickActionCard(
//         context,
//         'Reports',
//         Icons.assessment,
//         AppTheme.accentGreen,
//         () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) => const ReportsScreen(),
//             ),
//           );
//         },
//       ),
//     ),
//   ],
// ),

  SizedBox(
                height: 120,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    SizedBox(
                      width: 110,
                      child: _buildQuickActionCard(
                        context,
                        'Employees',
                        Icons.people,
                        AppTheme.accentBlue,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const EmployeesScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 110,
                      child: _buildQuickActionCard(
                        context,
                        'Analytics',
                        Icons.analytics,
                        AppTheme.primaryColor,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AnalyticsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 110,
                      child: _buildQuickActionCard(
                        context,
                        'Reports',
                        Icons.assessment,
                        AppTheme.accentGreen,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ReportsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 110,
                      child: _buildQuickActionCard(
                        context,
                        'Requests',
                        Icons.inbox,
                        Colors.orange,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RequestsManagementScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 110,
                      child: _buildQuickActionCard(
                        context,
                        'Management',
                        Icons.settings,
                        Colors.purple,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ShiftSiteManagementScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              
              const SizedBox(height: 24),

              // Stats Cards
              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: StatsCard(
                        title: 'Present',
                        value: stats!['present'].toString(),
                        icon: Icons.check_circle,
                        color: AppTheme.accentGreen,
                        subtitle: 'On time today',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatsCard(
                        title: 'Late',
                        value: stats['late'].toString(),
                        icon: Icons.schedule,
                        color: AppTheme.primaryColor,
                        subtitle: 'Late arrivals',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatsCard(
                        title: 'Absent',
                        value: stats['absent'].toString(),
                        icon: Icons.cancel,
                        color: AppTheme.accentRed,
                        subtitle: 'Not present',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatsCard(
                        title: 'Avg Hours',
                        value: stats['avgHours'].toStringAsFixed(1),
                        icon: Icons.access_time,
                        color: AppTheme.accentBlue,
                        subtitle: 'Average today',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Weekly Chart
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Weekly Attendance',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Last 7 days overview',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 200,
                          child: AttendanceChart(
                            attendanceList: attendance.attendanceList,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Recent Activity
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Recent Activity',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Text(
                                  'Latest attendance records',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ReportsScreen(),
                                  ),
                                );
                              },
                              child: const Text('View All'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        RecentActivityList(
                          attendanceList: attendance.attendanceList.take(5).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

 Widget _buildQuickActionCard(
  BuildContext context,
  String label,
  IconData icon,
  Color color,
  VoidCallback onTap,
) {
  return Card(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    elevation: 2,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: Theme.of(context).textTheme.titleSmall,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ],
        ),
      ),
    ),
  );
}

  
}
