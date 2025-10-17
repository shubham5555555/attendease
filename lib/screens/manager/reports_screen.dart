import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/employee_provider.dart';
import '../../models/attendance.dart';
import '../../widgets/report_summary_cards.dart';
import '../../widgets/attendance_report_table.dart';
import '../../theme/app_theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedPeriod = 'Today';
  DateTime? _customStartDate;
  DateTime? _customEndDate;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Attendance> _getFilteredRecords(AttendanceProvider attendance) {
    final now = DateTime.now();
    DateTime startDate;
    DateTime endDate = now.add(const Duration(days: 1));

    switch (_selectedPeriod) {
      case 'Today':
        startDate = DateTime(now.year, now.month, now.day);
        break;
      case 'This Week':
        startDate = now.subtract(Duration(days: now.weekday - 1));
        break;
      case 'This Month':
        startDate = DateTime(now.year, now.month, 1);
        break;
      case 'Custom':
        if (_customStartDate == null || _customEndDate == null) {
          return [];
        }
        startDate = _customStartDate!;
        endDate = _customEndDate!.add(const Duration(days: 1));
        break;
      default:
        startDate = DateTime(now.year, now.month, now.day);
    }

    var records = attendance.attendanceList.where((record) {
      return record.punchInTime.isAfter(startDate) &&
          record.punchInTime.isBefore(endDate);
    }).toList();

    if (_searchQuery.isNotEmpty) {
      records = records.where((record) {
        return record.employeeName
            .toLowerCase()
            .contains(_searchQuery.toLowerCase());
      }).toList();
    }

    return records;
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _customStartDate != null && _customEndDate != null
          ? DateTimeRange(start: _customStartDate!, end: _customEndDate!)
          : null,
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

    if (picked != null) {
      setState(() {
        _customStartDate = picked.start;
        _customEndDate = picked.end;
        _selectedPeriod = 'Custom';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final attendance = Provider.of<AttendanceProvider>(context);
    final employees = Provider.of<EmployeeProvider>(context);
    final records = _getFilteredRecords(attendance);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        backgroundColor: AppTheme.backgroundColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period Selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Report Period',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildPeriodChip('Today'),
                        _buildPeriodChip('This Week'),
                        _buildPeriodChip('This Month'),
                        _buildPeriodChip('Custom'),
                      ],
                    ),
                    if (_selectedPeriod == 'Custom' &&
                        _customStartDate != null &&
                        _customEndDate != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.date_range,
                              size: 20,
                              color: AppTheme.primaryColor,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${DateFormat('MMM d, y').format(_customStartDate!)} - ${DateFormat('MMM d, y').format(_customEndDate!)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: _selectDateRange,
                              child: const Text('Change'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Search
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by employee name...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
            const SizedBox(height: 24),

            // Summary Cards
            ReportSummaryCards(
              records: records,
              totalEmployees: employees.employees.length,
            ),
            const SizedBox(height: 24),

            // Records Table
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  crossAxisAlignment: CrossAxisAlignment.center,
  children: [
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Attendance Records',
          style: Theme.of(context).textTheme.titleLarge
               
        ),
        const SizedBox(height: 4),
        Text(
          '${records.length} ${records.length == 1 ? 'record' : 'records'} found',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: Colors.grey[600],
              ),
        ),
      ],
    ),
    if (records.isNotEmpty)
      Flexible(
        child: OutlinedButton.icon(
          onPressed: () {
            _exportToCSV(records);
          },
          icon: const Icon(Icons.download, size: 15),
          label:  Text(
            'Export CSV', style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(
                color: AppTheme.primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w600
              ),
            overflow: TextOverflow.ellipsis,
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.primaryColor,
            side: const BorderSide(color: AppTheme.primaryColor),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ),
  ],
),


                    const SizedBox(height: 20),
                    AttendanceReportTable(records: records),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodChip(String period) {
    final isSelected = _selectedPeriod == period;

    return ChoiceChip(
      label: Text(period),
      selected: isSelected,
      onSelected: (selected) {
        if (period == 'Custom') {
          _selectDateRange();
        } else {
          setState(() {
            _selectedPeriod = period;
          });
        }
      },
      selectedColor: AppTheme.primaryColor,
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.backgroundColor : AppTheme.textPrimary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  void _exportToCSV(List<Attendance> records) {
    final csv = StringBuffer();
    csv.writeln(
        'Employee Name,Date,Punch In,Punch Out,Hours Worked,Status,Location');

    for (var record in records) {
      csv.writeln(
        '${record.employeeName},'
        '${DateFormat('yyyy-MM-dd').format(record.punchInTime)},'
        '${DateFormat('HH:mm').format(record.punchInTime)},'
        '${record.punchOutTime != null ? DateFormat('HH:mm').format(record.punchOutTime!) : 'N/A'},'
        '${record.hoursWorked?.toStringAsFixed(2) ?? 'N/A'},'
        '${record.status},'
        '"${record.punchInLocation}"',
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('CSV data prepared (${records.length} records)'),
        backgroundColor: AppTheme.accentGreen,
        action: SnackBarAction(
          label: 'View',
          textColor: AppTheme.backgroundColor,
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('CSV Export'),
                content: SingleChildScrollView(
                  child: SelectableText(
                    csv.toString(),
                    style:
                        const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
