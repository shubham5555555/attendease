import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class ShiftSiteManagementScreen extends StatefulWidget {
  const ShiftSiteManagementScreen({super.key});

  @override
  State<ShiftSiteManagementScreen> createState() => _ShiftSiteManagementScreenState();
}

class _ShiftSiteManagementScreenState extends State<ShiftSiteManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Static data for demo - Replace with API calls
  final List<Map<String, dynamic>> _employees = [
    {
      'id': 'EMP001',
      'name': 'John Doe',
      'shift': 'Morning (9 AM - 5 PM)',
      'site': 'Main Office',
      'email': 'john.doe@company.com',
    },
    {
      'id': 'EMP002',
      'name': 'Jane Smith',
      'shift': 'Evening (2 PM - 10 PM)',
      'site': 'Branch Office A',
      'email': 'jane.smith@company.com',
    },
    {
      'id': 'EMP003',
      'name': 'Mike Johnson',
      'shift': 'Morning (9 AM - 5 PM)',
      'site': 'Main Office',
      'email': 'mike.johnson@company.com',
    },
    {
      'id': 'EMP004',
      'name': 'Sarah Wilson',
      'shift': 'Night (10 PM - 6 AM)',
      'site': 'Branch Office B',
      'email': 'sarah.wilson@company.com',
    },
  ];

  final List<Map<String, dynamic>> _shifts = [
    {
      'id': 1,
      'name': 'Morning Shift',
      'startTime': '09:00 AM',
      'endTime': '05:00 PM',
      'duration': '8 hours',
      'isActive': true,
    },
    {
      'id': 2,
      'name': 'Evening Shift',
      'startTime': '02:00 PM',
      'endTime': '10:00 PM',
      'duration': '8 hours',
      'isActive': true,
    },
    {
      'id': 3,
      'name': 'Night Shift',
      'startTime': '10:00 PM',
      'endTime': '06:00 AM',
      'duration': '8 hours',
      'isActive': true,
    },
  ];

  final List<Map<String, dynamic>> _sites = [
    {
      'id': 1,
      'name': 'Main Office',
      'address': '123 Business Street, City Center',
      'capacity': 50,
      'isActive': true,
    },
    {
      'id': 2,
      'name': 'Branch Office A',
      'address': '456 Industrial Ave, North District',
      'capacity': 30,
      'isActive': true,
    },
    {
      'id': 3,
      'name': 'Branch Office B',
      'address': '789 Corporate Blvd, South Zone',
      'capacity': 25,
      'isActive': true,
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
        title: const Text('Shift & Site Management'),
        backgroundColor: AppTheme.backgroundColor,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: const [
            Tab(icon: Icon(Icons.people), text: 'Employee Assignment'),
            Tab(icon: Icon(Icons.schedule), text: 'Shifts'),
            Tab(icon: Icon(Icons.location_city), text: 'Sites'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildEmployeeAssignmentTab(),
          _buildShiftsTab(),
          _buildSitesTab(),
        ],
      ),
    );
  }

  // Employee Assignment Tab
  Widget _buildEmployeeAssignmentTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade300),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Manage employee shift and site assignments',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _employees.length,
            itemBuilder: (context, index) {
              final employee = _employees[index];
              return _buildEmployeeCard(employee);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmployeeCard(Map<String, dynamic> employee) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
                  child: Text(
                    employee['name'].toString().substring(0, 1),
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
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
                        employee['name'],
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        employee['id'],
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Shift',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      Text(
                        employee['shift'],
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.green),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Site',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      Text(
                        employee['site'],
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showEditShiftDialog(employee),
                    icon: const Icon(Icons.schedule, size: 16),
                    label: const Text('Change Shift'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange,
                      side: const BorderSide(color: Colors.orange),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showEditSiteDialog(employee),
                    icon: const Icon(Icons.location_on, size: 16),
                    label: const Text('Change Site'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green,
                      side: const BorderSide(color: Colors.green),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Shifts Tab
  Widget _buildShiftsTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.1),
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade300),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Manage work shifts and timings',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _showAddShiftDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Shift'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _shifts.length,
            itemBuilder: (context, index) {
              final shift = _shifts[index];
              return _buildShiftCard(shift);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildShiftCard(Map<String, dynamic> shift) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.schedule, color: Colors.orange),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shift['name'],
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        'Duration: ${shift['duration']}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: shift['isActive']
                        ? AppTheme.accentGreen.withOpacity(0.2)
                        : Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    shift['isActive'] ? 'ACTIVE' : 'INACTIVE',
                    style: TextStyle(
                      color: shift['isActive'] ? AppTheme.accentGreen : Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildInfoColumn(
                    'Start Time',
                    shift['startTime'],
                    Icons.access_time,
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.grey.shade300,
                ),
                Expanded(
                  child: _buildInfoColumn(
                    'End Time',
                    shift['endTime'],
                    Icons.schedule,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showEditShiftTimingDialog(shift),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: const BorderSide(color: AppTheme.primaryColor),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _toggleShiftStatus(shift),
                    icon: Icon(
                      shift['isActive'] ? Icons.toggle_on : Icons.toggle_off,
                      size: 16,
                    ),
                    label: Text(shift['isActive'] ? 'Deactivate' : 'Activate'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: shift['isActive']
                          ? AppTheme.accentRed
                          : AppTheme.accentGreen,
                      side: BorderSide(
                        color: shift['isActive']
                            ? AppTheme.accentRed
                            : AppTheme.accentGreen,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Sites Tab
  Widget _buildSitesTab() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade300),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Manage work locations and sites',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _showAddSiteDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Site'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _sites.length,
            itemBuilder: (context, index) {
              final site = _sites[index];
              return _buildSiteCard(site);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSiteCard(Map<String, dynamic> site) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.location_city, color: Colors.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        site['name'],
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        'Capacity: ${site['capacity']} employees',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: site['isActive']
                        ? AppTheme.accentGreen.withOpacity(0.2)
                        : Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    site['isActive'] ? 'ACTIVE' : 'INACTIVE',
                    style: TextStyle(
                      color: site['isActive'] ? AppTheme.accentGreen : Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    site['address'],
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showEditSiteDetailsDialog(site),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: const BorderSide(color: AppTheme.primaryColor),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _toggleSiteStatus(site),
                    icon: Icon(
                      site['isActive'] ? Icons.toggle_on : Icons.toggle_off,
                      size: 16,
                    ),
                    label: Text(site['isActive'] ? 'Deactivate' : 'Activate'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: site['isActive']
                          ? AppTheme.accentRed
                          : AppTheme.accentGreen,
                      side: BorderSide(
                        color: site['isActive']
                            ? AppTheme.accentRed
                            : AppTheme.accentGreen,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  // Dialog Methods
  void _showEditShiftDialog(Map<String, dynamic> employee) {
    String selectedShift = employee['shift'];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.schedule, color: Colors.orange),
            const SizedBox(width: 8),
            Expanded(child: Text('Change Shift - ${employee['name']}')),
          ],
        ),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedShift,
                  decoration: const InputDecoration(
                    labelText: 'Select Shift',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    'Morning (9 AM - 5 PM)',
                    'Evening (2 PM - 10 PM)',
                    'Night (10 PM - 6 AM)',
                  ].map((shift) {
                    return DropdownMenuItem(value: shift, child: Text(shift));
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedShift = value!;
                    });
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                employee['shift'] = selectedShift;
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Shift updated for ${employee['name']}'),
                  backgroundColor: AppTheme.accentGreen,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showEditSiteDialog(Map<String, dynamic> employee) {
    String selectedSite = employee['site'];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.location_on, color: Colors.green),
            const SizedBox(width: 8),
            Expanded(child: Text('Change Site - ${employee['name']}')),
          ],
        ),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedSite,
                  decoration: const InputDecoration(
                    labelText: 'Select Site',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    'Main Office',
                    'Branch Office A',
                    'Branch Office B',
                    'Remote Work',
                  ].map((site) {
                    return DropdownMenuItem(value: site, child: Text(site));
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedSite = value!;
                    });
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                employee['site'] = selectedSite;
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Site updated for ${employee['name']}'),
                  backgroundColor: AppTheme.accentGreen,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showAddShiftDialog() {
    final nameController = TextEditingController();
    final startTimeController = TextEditingController();
    final endTimeController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.add, color: Colors.orange),
            SizedBox(width: 8),
            Text('Add New Shift'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Shift Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: startTimeController,
                decoration: const InputDecoration(
                  labelText: 'Start Time (e.g., 09:00 AM)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: endTimeController,
                decoration: const InputDecoration(
                  labelText: 'End Time (e.g., 05:00 PM)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  startTimeController.text.isNotEmpty &&
                  endTimeController.text.isNotEmpty) {
                setState(() {
                  _shifts.add({
                    'id': _shifts.length + 1,
                    'name': nameController.text,
                    'startTime': startTimeController.text,
                    'endTime': endTimeController.text,
                    'duration': '8 hours',
                    'isActive': true,
                  });
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('New shift added successfully'),
                    backgroundColor: AppTheme.accentGreen,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditShiftTimingDialog(Map<String, dynamic> shift) {
    final startTimeController = TextEditingController(text: shift['startTime']);
    final endTimeController = TextEditingController(text: shift['endTime']);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.edit, color: Colors.orange),
            const SizedBox(width: 8),
            Expanded(child: Text('Edit ${shift['name']}')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: startTimeController,
              decoration: const InputDecoration(
                labelText: 'Start Time',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: endTimeController,
              decoration: const InputDecoration(
                labelText: 'End Time',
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
              setState(() {
                shift['startTime'] = startTimeController.text;
                shift['endTime'] = endTimeController.text;
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Shift timing updated'),
                  backgroundColor: AppTheme.accentGreen,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showAddSiteDialog() {
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final capacityController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.add, color: Colors.green),
            SizedBox(width: 8),
            Text('Add New Site'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Site Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: addressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: capacityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Capacity',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  addressController.text.isNotEmpty &&
                  capacityController.text.isNotEmpty) {
                setState(() {
                  _sites.add({
                    'id': _sites.length + 1,
                    'name': nameController.text,
                    'address': addressController.text,
                    'capacity': int.parse(capacityController.text),
                    'isActive': true,
                  });
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('New site added successfully'),
                    backgroundColor: AppTheme.accentGreen,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditSiteDetailsDialog(Map<String, dynamic> site) {
    final nameController = TextEditingController(text: site['name']);
    final addressController = TextEditingController(text: site['address']);
    final capacityController = TextEditingController(text: site['capacity'].toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.edit, color: Colors.green),
            SizedBox(width: 8),
            Text('Edit Site Details'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Site Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: addressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: capacityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Capacity',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                site['name'] = nameController.text;
                site['address'] = addressController.text;
                site['capacity'] = int.parse(capacityController.text);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Site details updated'),
                  backgroundColor: AppTheme.accentGreen,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _toggleShiftStatus(Map<String, dynamic> shift) {
    setState(() {
      shift['isActive'] = !shift['isActive'];
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Shift ${shift['isActive'] ? 'activated' : 'deactivated'}',
        ),
        backgroundColor: shift['isActive'] ? AppTheme.accentGreen : Colors.grey,
      ),
    );
  }

  void _toggleSiteStatus(Map<String, dynamic> site) {
    setState(() {
      site['isActive'] = !site['isActive'];
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Site ${site['isActive'] ? 'activated' : 'deactivated'}',
        ),
        backgroundColor: site['isActive'] ? AppTheme.accentGreen : Colors.grey,
      ),
    );
  }
}
