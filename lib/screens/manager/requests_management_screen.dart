import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';

class RequestsManagementScreen extends StatefulWidget {
  const RequestsManagementScreen({super.key});

  @override
  State<RequestsManagementScreen> createState() => _RequestsManagementScreenState();
}

class _RequestsManagementScreenState extends State<RequestsManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'All';

  // Static data for demo - Replace with API calls
  final List<Map<String, dynamic>> _leaveRequests = [
    {
      'id': 1,
      'employeeName': 'John Doe',
      'employeeId': 'EMP001',
      'type': 'Casual Leave',
      'startDate': DateTime(2025, 10, 28),
      'endDate': DateTime(2025, 10, 30),
      'days': 3,
      'reason': 'Family function',
      'status': 'pending',
      'submittedDate': DateTime(2025, 10, 24),
    },
    {
      'id': 2,
      'employeeName': 'Jane Smith',
      'employeeId': 'EMP002',
      'type': 'Sick Leave',
      'startDate': DateTime(2025, 10, 25),
      'endDate': DateTime(2025, 10, 26),
      'days': 2,
      'reason': 'Medical appointment',
      'status': 'pending',
      'submittedDate': DateTime(2025, 10, 23),
    },
    {
      'id': 3,
      'employeeName': 'Mike Johnson',
      'employeeId': 'EMP003',
      'type': 'Paid Leave',
      'startDate': DateTime(2025, 10, 20),
      'endDate': DateTime(2025, 10, 22),
      'days': 3,
      'reason': 'Personal work',
      'status': 'approved',
      'submittedDate': DateTime(2025, 10, 15),
    },
  ];

  final List<Map<String, dynamic>> _shiftChangeRequests = [
    {
      'id': 1,
      'employeeName': 'Sarah Wilson',
      'employeeId': 'EMP004',
      'currentShift': 'Morning (9 AM - 5 PM)',
      'requestedShift': 'Evening (2 PM - 10 PM)',
      'effectiveDate': DateTime(2025, 11, 1),
      'reason': 'Personal commitments in morning',
      'status': 'pending',
      'submittedDate': DateTime(2025, 10, 23),
    },
    {
      'id': 2,
      'employeeName': 'Tom Brown',
      'employeeId': 'EMP005',
      'currentShift': 'Evening (2 PM - 10 PM)',
      'requestedShift': 'Morning (9 AM - 5 PM)',
      'effectiveDate': DateTime(2025, 10, 28),
      'reason': 'Health reasons',
      'status': 'pending',
      'submittedDate': DateTime(2025, 10, 22),
    },
  ];

  final List<Map<String, dynamic>> _siteChangeRequests = [
    {
      'id': 1,
      'employeeName': 'Lisa Anderson',
      'employeeId': 'EMP006',
      'currentSite': 'Main Office',
      'requestedSite': 'Branch Office A',
      'effectiveDate': DateTime(2025, 11, 5),
      'reason': 'Closer to home',
      'status': 'pending',
      'submittedDate': DateTime(2025, 10, 24),
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Requests'),
        backgroundColor: AppTheme.backgroundColor,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: [
            Tab(
              icon: const Icon(Icons.beach_access),
              text: 'Leave (${_getFilteredLeaveRequests().length})',
            ),
            Tab(
              icon: const Icon(Icons.schedule),
              text: 'Shift (${_getFilteredShiftRequests().length})',
            ),
            Tab(
              icon: const Icon(Icons.location_on),
              text: 'Site (${_getFilteredSiteRequests().length})',
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildLeaveRequestsList(),
                _buildShiftChangeList(),
                _buildSiteChangeList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.filter_list, size: 20),
          const SizedBox(width: 8),
          Text(
            'Filter:',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedFilter,
                  isExpanded: true,
                  icon: const Icon(Icons.arrow_drop_down),
                  items: ['All', 'Pending', 'Approved', 'Rejected'].map((filter) {
                    IconData icon;
                    Color color;
                    
                    switch (filter) {
                      case 'Pending':
                        icon = Icons.access_time;
                        color = Colors.orange;
                        break;
                      case 'Approved':
                        icon = Icons.check_circle;
                        color = AppTheme.accentGreen;
                        break;
                      case 'Rejected':
                        icon = Icons.cancel;
                        color = AppTheme.accentRed;
                        break;
                      default:
                        icon = Icons.list;
                        color = AppTheme.primaryColor;
                    }
                    
                    return DropdownMenuItem<String>(
                      value: filter,
                      child: Row(
                        children: [
                          Icon(icon, size: 18, color: color),
                          const SizedBox(width: 8),
                          Text(filter),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedFilter = value!;
                    });
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredLeaveRequests() {
    if (_selectedFilter == 'All') return _leaveRequests;
    return _leaveRequests
        .where((req) => req['status'] == _selectedFilter.toLowerCase())
        .toList();
  }

  List<Map<String, dynamic>> _getFilteredShiftRequests() {
    if (_selectedFilter == 'All') return _shiftChangeRequests;
    return _shiftChangeRequests
        .where((req) => req['status'] == _selectedFilter.toLowerCase())
        .toList();
  }

  List<Map<String, dynamic>> _getFilteredSiteRequests() {
    if (_selectedFilter == 'All') return _siteChangeRequests;
    return _siteChangeRequests
        .where((req) => req['status'] == _selectedFilter.toLowerCase())
        .toList();
  }

  Widget _buildLeaveRequestsList() {
    final requests = _getFilteredLeaveRequests();
    if (requests.isEmpty) {
      return _buildEmptyState('No leave requests found');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        return _buildLeaveRequestCard(request);
      },
    );
  }

  Widget _buildShiftChangeList() {
    final requests = _getFilteredShiftRequests();
    if (requests.isEmpty) {
      return _buildEmptyState('No shift change requests found');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        return _buildShiftChangeCard(request);
      },
    );
  }

  Widget _buildSiteChangeList() {
    final requests = _getFilteredSiteRequests();
    if (requests.isEmpty) {
      return _buildEmptyState('No site change requests found');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        return _buildSiteChangeCard(request);
      },
    );
  }

  Widget _buildLeaveRequestCard(Map<String, dynamic> request) {
    final df = DateFormat('MMM d, yyyy');
    final status = request['status'] as String;
    final isPending = status == 'pending';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue.withOpacity(0.2),
                  child: Text(
                    request['employeeName'].toString().substring(0, 1),
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request['employeeName'],
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        request['employeeId'],
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(status),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow(Icons.category, 'Type', request['type']),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.calendar_today,
              'Period',
              '${df.format(request['startDate'])} - ${df.format(request['endDate'])}',
            ),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.event_note, 'Duration', '${request['days']} day(s)'),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.description, 'Reason', request['reason']),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.access_time,
              'Submitted',
              df.format(request['submittedDate']),
            ),
            if (isPending) ...[
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handleReject(request, 'leave'),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Reject'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handleApprove(request, 'leave'),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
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

  Widget _buildShiftChangeCard(Map<String, dynamic> request) {
    final df = DateFormat('MMM d, yyyy');
    final status = request['status'] as String;
    final isPending = status == 'pending';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.orange.withOpacity(0.2),
                  child: Text(
                    request['employeeName'].toString().substring(0, 1),
                    style: const TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request['employeeName'],
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        request['employeeId'],
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(status),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow(Icons.schedule, 'Current Shift', request['currentShift']),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.access_time, 'Requested Shift', request['requestedShift']),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.calendar_today,
              'Effective From',
              df.format(request['effectiveDate']),
            ),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.description, 'Reason', request['reason']),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.access_time,
              'Submitted',
              df.format(request['submittedDate']),
            ),
            if (isPending) ...[
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handleReject(request, 'shift'),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Reject'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handleApprove(request, 'shift'),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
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

  Widget _buildSiteChangeCard(Map<String, dynamic> request) {
    final df = DateFormat('MMM d, yyyy');
    final status = request['status'] as String;
    final isPending = status == 'pending';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.green.withOpacity(0.2),
                  child: Text(
                    request['employeeName'].toString().substring(0, 1),
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request['employeeName'],
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        request['employeeId'],
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(status),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow(Icons.business, 'Current Site', request['currentSite']),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.location_city, 'Requested Site', request['requestedSite']),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.calendar_today,
              'Effective From',
              df.format(request['effectiveDate']),
            ),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.description, 'Reason', request['reason']),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.access_time,
              'Submitted',
              df.format(request['submittedDate']),
            ),
            if (isPending) ...[
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handleReject(request, 'site'),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Reject'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handleApprove(request, 'site'),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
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

  Widget _buildStatusChip(String status) {
    Color color;
    IconData icon;

    switch (status) {
      case 'approved':
        color = AppTheme.accentGreen;
        icon = Icons.check_circle;
        break;
      case 'rejected':
        color = AppTheme.accentRed;
        icon = Icons.cancel;
        break;
      default:
        color = Colors.orange;
        icon = Icons.access_time;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            status.toUpperCase(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  void _handleApprove(Map<String, dynamic> request, String type) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppTheme.accentGreen),
            SizedBox(width: 8),
            Text('Approve Request'),
          ],
        ),
        content: Text(
          'Are you sure you want to approve this ${type} request for ${request['employeeName']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Call API to approve request
              setState(() {
                request['status'] = 'approved';
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Request approved successfully'),
                  backgroundColor: AppTheme.accentGreen,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentGreen,
            ),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  void _handleReject(Map<String, dynamic> request, String type) {
    final reasonController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.cancel, color: AppTheme.accentRed),
            SizedBox(width: 8),
            Text('Reject Request'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to reject this ${type} request for ${request['employeeName']}?',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Reason for rejection (optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Call API to reject request
              setState(() {
                request['status'] = 'rejected';
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Request rejected'),
                  backgroundColor: AppTheme.accentRed,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentRed,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }
}
