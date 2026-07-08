import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import 'leave_apply_screen.dart';

class MyLeaveScreen extends StatefulWidget {
  const MyLeaveScreen({super.key});

  @override
  State<MyLeaveScreen> createState() => _MyLeaveScreenState();
}

class _MyLeaveScreenState extends State<MyLeaveScreen> {
  // Static data for leave balance
  final Map<String, int> leaveBalance = {
    'Casual': 8,
    'Sick': 6,
    'Earned': 10,
    'Paid': 12,
     'Unpaid': 9,
  };

  // Static data for leave requests
  final List<Map<String, dynamic>> leaveRequests = [
    {
      'type': 'Casual Leave',
      'startDate': DateTime(2025, 10, 15),
      'endDate': DateTime(2025, 10, 17),
      'days': 3,
      'reason': 'Family function',
      'status': 'approved',
    },
    {
      'type': 'Sick Leave',
      'startDate': DateTime(2025, 9, 20),
      'endDate': DateTime(2025, 9, 21),
      'days': 2,
      'reason': 'Medical appointment',
      'status': 'approved',
    },
    {
      'type': 'Paid Leave',
      'startDate': DateTime(2025, 12, 20),
      'endDate': DateTime(2025, 12, 24),
      'days': 5,
      'reason': 'Christmas vacation',
      'status': 'pending',
    },
    {
      'type': 'Earned Leave',
      'startDate': DateTime(2025, 11, 5),
      'endDate': DateTime(2025, 11, 8),
      'days': 4,
      'reason': 'Vacation',
      'status': 'pending',
    },
    {
      'type': 'Casual Leave',
      'startDate': DateTime(2025, 8, 12),
      'endDate': DateTime(2025, 8, 12),
      'days': 1,
      'reason': 'Personal work',
      'status': 'rejected',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('MMM d, yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Leave'),
        backgroundColor: AppTheme.backgroundColor,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Simulate refresh
          await Future.delayed(const Duration(seconds: 1));
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Leave data refreshed')),
            );
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Leave Balance Summary
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.account_balance_wallet,
                            color: AppTheme.primaryColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Leave Balance',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Text(
                                'Your available leave days',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildLeaveBalanceCard(
                            context,
                            'Casual',
                            leaveBalance['Casual']!,
                            Colors.blue,
                            Icons.wb_sunny,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildLeaveBalanceCard(
                            context,
                            'Sick',
                            leaveBalance['Sick']!,
                            Colors.red,
                            Icons.local_hospital,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _buildLeaveBalanceCard(
                            context,
                            'Unpaid',
                            leaveBalance['Unpaid']!,
                            Colors.orange,
                            Icons.money_off,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildLeaveBalanceCard(
                            context,
                            'Paid',
                            leaveBalance['Paid']!,
                            Colors.purple,
                            Icons.payments,
                          ),
                        ),
                      ],
                    ),
                    // const SizedBox(height: 10),
                    // _buildLeaveBalanceCard(
                    //   context,
                    //   'Unpaid',
                    //   leaveBalance['Unpaid']!,
                    //   Colors.orange,
                    //   Icons.money_off,
                    // ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Leave History Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Leave Requests',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  '${leaveRequests.length} requests',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Leave History List
            ...leaveRequests.map((leave) {
              Color statusColor;
              Color statusBgColor;
              IconData statusIcon;

              switch (leave['status']) {
                case 'approved':
                  statusColor = Colors.green;
                  statusBgColor = Colors.green[100]!;
                  statusIcon = Icons.check_circle;
                  break;
                case 'pending':
                  statusColor = Colors.orange;
                  statusBgColor = Colors.orange[100]!;
                  statusIcon = Icons.access_time;
                  break;
                case 'rejected':
                  statusColor = Colors.red;
                  statusBgColor = Colors.red[100]!;
                  statusIcon = Icons.cancel;
                  break;
                default:
                  statusColor = Colors.grey;
                  statusBgColor = Colors.grey[100]!;
                  statusIcon = Icons.help;
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.beach_access,
                                  color: AppTheme.primaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    leave['type'],
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: statusBgColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(statusIcon, size: 14, color: statusColor),
                                const SizedBox(width: 4),
                                Text(
                                  leave['status'].toUpperCase(),
                                  style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            '${df.format(leave['startDate'])} - ${df.format(leave['endDate'])}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[700],
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.event_note, size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            '${leave['days']} day${leave['days'] > 1 ? 's' : ''}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Reason: ${leave['reason']}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 24),
            // Apply Leave Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LeaveApplyScreen(),
                    ),
                  );
                  if (result == true && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Leave application submitted successfully')),
                    );
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text('Apply for New Leave'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaveBalanceCard(
    BuildContext context,
    String title,
    int days,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.7),
            color.withOpacity(0.5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$days',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 3),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  'days',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

