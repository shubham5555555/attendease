import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';

class RequestScreen extends StatefulWidget {
  const RequestScreen({super.key});

  @override
  State<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Leave Request Form
  final _leaveFormKey = GlobalKey<FormState>();
  String _selectedLeaveType = 'Casual';
  DateTime? _leaveStartDate;
  DateTime? _leaveEndDate;
  final _leaveReasonController = TextEditingController();
  
  // Shift Change Request Form
  final _shiftFormKey = GlobalKey<FormState>();
  String _currentShift = 'Morning (9 AM - 5 PM)';
  String _requestedShift = 'Evening (2 PM - 10 PM)';
  DateTime? _shiftChangeDate;
  final _shiftReasonController = TextEditingController();
  
  // Site Change Request Form
  final _siteFormKey = GlobalKey<FormState>();
  String _currentSite = 'Main Office';
  String _requestedSite = 'Branch Office A';
  DateTime? _siteChangeDate;
  final _siteReasonController = TextEditingController();

  final List<String> _leaveTypes = ['Casual', 'Sick', 'Earned', 'Paid', 'Unpaid'];
  final List<String> _shifts = [
    'Morning (9 AM - 5 PM)',
    'Evening (2 PM - 10 PM)',
    'Night (10 PM - 6 AM)',
  ];
  final List<String> _sites = [
    'Main Office',
    'Branch Office A',
    'Branch Office B',
    'Remote Work',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _leaveReasonController.dispose();
    _shiftReasonController.dispose();
    _siteReasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Requests'),
        backgroundColor: AppTheme.backgroundColor,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: const [
            Tab(icon: Icon(Icons.beach_access), text: 'Leave'),
            Tab(icon: Icon(Icons.schedule), text: 'Shift Change'),
            Tab(icon: Icon(Icons.location_on), text: 'Site Change'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLeaveRequestTab(),
          _buildShiftChangeTab(),
          _buildSiteChangeTab(),
        ],
      ),
    );
  }

  // Leave Request Tab
  Widget _buildLeaveRequestTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _leaveFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Leave Request', Icons.beach_access, Colors.blue),
            const SizedBox(height: 20),
            
            // Leave Type Dropdown
            Text(
              'Leave Type',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedLeaveType,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.category),
              ),
              items: _leaveTypes.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedLeaveType = value!;
                });
              },
            ),
            const SizedBox(height: 20),
            
            // Date Range Selection
            Text(
              'Leave Period',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildDateField(
                    context,
                    'Start Date',
                    _leaveStartDate,
                    (date) => setState(() => _leaveStartDate = date),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDateField(
                    context,
                    'End Date',
                    _leaveEndDate,
                    (date) => setState(() => _leaveEndDate = date),
                  ),
                ),
              ],
            ),
            if (_leaveStartDate != null && _leaveEndDate != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Duration: ${_leaveEndDate!.difference(_leaveStartDate!).inDays + 1} day(s)',
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            const SizedBox(height: 20),
            
            // Reason
            Text(
              'Reason',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _leaveReasonController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Enter reason for leave...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a reason';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            
            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _submitLeaveRequest,
                icon: const Icon(Icons.send),
                label: const Text('Submit Leave Request'),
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
          ],
        ),
      ),
    );
  }

  // Shift Change Tab
  Widget _buildShiftChangeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _shiftFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Shift Change Request', Icons.schedule, Colors.orange),
            const SizedBox(height: 20),
            
            // Current Shift
            Text(
              'Current Shift',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _currentShift,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.schedule),
              ),
              items: _shifts.map((shift) {
                return DropdownMenuItem(value: shift, child: Text(shift));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _currentShift = value!;
                });
              },
            ),
            const SizedBox(height: 20),
            
            // Requested Shift
            Text(
              'Requested Shift',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _requestedShift,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.access_time),
              ),
              items: _shifts.map((shift) {
                return DropdownMenuItem(value: shift, child: Text(shift));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _requestedShift = value!;
                });
              },
            ),
            const SizedBox(height: 20),
            
            // Effective Date
            Text(
              'Effective From',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _buildDateField(
              context,
              'Select Date',
              _shiftChangeDate,
              (date) => setState(() => _shiftChangeDate = date),
            ),
            const SizedBox(height: 20),
            
            // Reason
            Text(
              'Reason for Change',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _shiftReasonController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Enter reason for shift change...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a reason';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            
            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _submitShiftChangeRequest,
                icon: const Icon(Icons.send),
                label: const Text('Submit Shift Change Request'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Site Change Tab
  Widget _buildSiteChangeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _siteFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Site Change Request', Icons.location_on, Colors.green),
            const SizedBox(height: 20),
            
            // Current Site
            Text(
              'Current Site',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _currentSite,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.business),
              ),
              items: _sites.map((site) {
                return DropdownMenuItem(value: site, child: Text(site));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _currentSite = value!;
                });
              },
            ),
            const SizedBox(height: 20),
            
            // Requested Site
            Text(
              'Requested Site',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _requestedSite,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.location_city),
              ),
              items: _sites.map((site) {
                return DropdownMenuItem(value: site, child: Text(site));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _requestedSite = value!;
                });
              },
            ),
            const SizedBox(height: 20),
            
            // Effective Date
            Text(
              'Effective From',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _buildDateField(
              context,
              'Select Date',
              _siteChangeDate,
              (date) => setState(() => _siteChangeDate = date),
            ),
            const SizedBox(height: 20),
            
            // Reason
            Text(
              'Reason for Change',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _siteReasonController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Enter reason for site change...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a reason';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            
            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _submitSiteChangeRequest,
                icon: const Icon(Icons.send),
                label: const Text('Submit Site Change Request'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper Widgets
  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                ),
                Text(
                  'Fill out the form below to submit your request',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateField(
    BuildContext context,
    String label,
    DateTime? selectedDate,
    Function(DateTime) onDateSelected,
  ) {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: selectedDate ?? DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: AppTheme.primaryColor,
                  onPrimary: AppTheme.backgroundColor,
                  surface: AppTheme.surfaceColor,
                  onSurface: AppTheme.textPrimary,
                ),
              ),
              child: child!,
            );
          },
        );
        if (date != null) {
          onDateSelected(date);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, size: 20),
            const SizedBox(width: 12),
            Text(
              selectedDate != null
                  ? DateFormat('MMM d, yyyy').format(selectedDate)
                  : label,
              style: TextStyle(
                color: selectedDate != null ? AppTheme.textPrimary : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Submit Methods
  void _submitLeaveRequest() {
    if (_leaveFormKey.currentState!.validate()) {
      if (_leaveStartDate == null || _leaveEndDate == null) {
        _showErrorDialog('Please select start and end dates');
        return;
      }
      if (_leaveEndDate!.isBefore(_leaveStartDate!)) {
        _showErrorDialog('End date must be after start date');
        return;
      }

      // TODO: Implement API call to submit leave request
      _showSuccessDialog(
        'Leave Request Submitted',
        'Your $_selectedLeaveType leave request has been submitted for approval.',
      );
      
      // Clear form
      setState(() {
        _leaveStartDate = null;
        _leaveEndDate = null;
        _leaveReasonController.clear();
      });
    }
  }

  void _submitShiftChangeRequest() {
    if (_shiftFormKey.currentState!.validate()) {
      if (_shiftChangeDate == null) {
        _showErrorDialog('Please select effective date');
        return;
      }
      if (_currentShift == _requestedShift) {
        _showErrorDialog('Current and requested shifts cannot be the same');
        return;
      }

      // TODO: Implement API call to submit shift change request
      _showSuccessDialog(
        'Shift Change Request Submitted',
        'Your shift change request has been submitted for approval.',
      );
      
      // Clear form
      setState(() {
        _shiftChangeDate = null;
        _shiftReasonController.clear();
      });
    }
  }

  void _submitSiteChangeRequest() {
    if (_siteFormKey.currentState!.validate()) {
      if (_siteChangeDate == null) {
        _showErrorDialog('Please select effective date');
        return;
      }
      if (_currentSite == _requestedSite) {
        _showErrorDialog('Current and requested sites cannot be the same');
        return;
      }

      // TODO: Implement API call to submit site change request
      _showSuccessDialog(
        'Site Change Request Submitted',
        'Your site change request has been submitted for approval.',
      );
      
      // Clear form
      setState(() {
        _siteChangeDate = null;
        _siteReasonController.clear();
      });
    }
  }

  // Dialog Methods
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error, color: AppTheme.accentRed),
            SizedBox(width: 8),
            Text('Error'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: AppTheme.accentGreen),
            const SizedBox(width: 8),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
