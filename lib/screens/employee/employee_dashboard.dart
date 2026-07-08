import 'package:attend_ease/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
//import 'package:intl/intl.dart';
//import '../../providers/auth_provider.dart';
import '../../providers/attendance_provider.dart';
import '../../widgets/employee_app_bar.dart';
import '../../widgets/clock_widget.dart';
import '../../widgets/punch_button.dart';
import '../../widgets/today_status_card.dart';
import 'attendance_history_screen.dart';
import 'employee_profile_screen.dart';
import 'punch_in_screen.dart';
import 'punch_out_screen.dart';
import 'my_leave_screen.dart';
import 'request_screen.dart';

class EmployeeDashboard extends StatefulWidget {
  const EmployeeDashboard({super.key});

  @override
  State<EmployeeDashboard> createState() => _EmployeeDashboardState();
}

class _EmployeeDashboardState extends State<EmployeeDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final attendance = Provider.of<AttendanceProvider>(context, listen: false);
    
    if (auth.currentUser != null) {
      await attendance.loadTodayAttendance(auth.currentUser!.id);
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final attendance = Provider.of<AttendanceProvider>(context);
    final user = auth.currentUser!;
    final todayAttendance = attendance.todayAttendance;
    final hasPunchedIn = todayAttendance != null;
    final hasPunchedOut = todayAttendance?.punchOutTime != null;

    return Scaffold(
      appBar: EmployeeAppBar(user: user),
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
                '${_getGreeting()},',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              Text(
                '${user.name}!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
              ),
              const SizedBox(height: 24),

              // Clock
              const ClockWidget(),
              const SizedBox(height: 24),

              // Quick Actions
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick Actions',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Access your attendance features',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      _buildQuickActionButton(
                        context,
                        icon: Icons.calendar_today,
                        label: 'View Attendance History',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AttendanceHistoryScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildQuickActionButton(
                        context,
                        icon: Icons.person_outline,
                        label: 'My Profile',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const EmployeeProfileScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildQuickActionButton(
                        context,
                        icon: Icons.beach_access,
                        label: 'My Leave',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MyLeaveScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildQuickActionButton(
                        context,
                        icon: Icons.assignment,
                        label: 'My Requests',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RequestScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Punch In/Out Buttons
              Row(
                children: [
                  Expanded(
                    child: PunchButton(
                      label: 'Punch In',
                      subtitle: 'Start your workday with selfie verification',
                      icon: Icons.login,
                      isEnabled: !hasPunchedIn,
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PunchInScreen(),
                          ),
                        );
                        if (result == true) {
                          _loadData();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: PunchButton(
                      label: 'Punch Out',
                      subtitle: 'End your workday with selfie verification',
                      icon: Icons.logout,
                      isEnabled: hasPunchedIn && !hasPunchedOut,
                      isPrimary: false,
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PunchOutScreen(
                              attendance: todayAttendance!,
                            ),
                          ),
                        );
                        if (result == true) {
                          _loadData();
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Today's Status
              if (hasPunchedIn) TodayStatusCard(attendance: todayAttendance),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Icon(Icons.chevron_right, size: 24),
          ],
        ),
      ),
    );
  }
}
