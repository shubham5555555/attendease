import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/employee_provider.dart';
import '../../providers/report_provider.dart';
import '../../models/attendance.dart';
import '../../models/report_response.dart';
import '../../widgets/report_summary_cards.dart';
import '../../widgets/attendance_report_table.dart';
import '../../widgets/error_display.dart';
import '../../theme/app_theme.dart';
import '../../services/export_service.dart';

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
  bool _useApiData = true; // Toggle between local and API data

  @override
  void initState() {
    super.initState();
    // Load initial report data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReport();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Load report from API
  Future<void> _loadReport() async {
    if (!_useApiData) return;

    final reportProvider = Provider.of<ReportProvider>(context, listen: false);
    final now = DateTime.now();
    DateTime startDate;
    DateTime endDate = now;

    switch (_selectedPeriod) {
      case 'Today':
        startDate = DateTime(now.year, now.month, now.day);
        endDate = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;
      case 'This Week':
        startDate = now.subtract(Duration(days: now.weekday - 1));
        break;
      case 'This Month':
        startDate = DateTime(now.year, now.month, 1);
        break;
      case 'Custom':
        if (_customStartDate == null || _customEndDate == null) {
          return;
        }
        startDate = _customStartDate!;
        endDate = _customEndDate!;
        break;
      default:
        startDate = DateTime(now.year, now.month, now.day);
    }

    // Format dates for API (YYYY-MM-DD)
    final startDateStr = DateFormat('yyyy-MM-dd').format(startDate);
    final endDateStr = DateFormat('yyyy-MM-dd').format(endDate);

    // Use POST method with body as per API specification
    await reportProvider.generateReportPost(
      startDate: startDateStr,
      endDate: endDateStr,
    );
  }

  /// Convert API report records to Attendance model for compatibility
  List<Attendance> _getApiFilteredRecords(ReportProvider reportProvider) {
    var apiRecords = reportProvider.records
        .map((record) => _convertReportRecordToAttendance(record))
        .toList();

    if (_searchQuery.isNotEmpty) {
      apiRecords = apiRecords.where((record) {
        return record.employeeName
            .toLowerCase()
            .contains(_searchQuery.toLowerCase());
      }).toList();
    }

    return apiRecords;
  }

  /// Convert ReportRecord to Attendance model
  Attendance _convertReportRecordToAttendance(ReportRecord record) {
    DateTime punchInTime;
    DateTime? punchOutTime;

    try {
      // Parse date and time
      if (record.punchInTime != null) {
        punchInTime = DateTime.parse(record.punchInTime!);
      } else {
        punchInTime = DateTime.parse(record.date);
      }

      if (record.punchOutTime != null) {
        punchOutTime = DateTime.parse(record.punchOutTime!);
      }
    } catch (e) {
      // Fallback to current time if parsing fails
      punchInTime = DateTime.now();
      punchOutTime = null;
    }

    return Attendance(
      id: record.employeeId,
      employeeId: record.employeeId,
      employeeName: record.employeeName,
      punchInTime: punchInTime,
      punchInPhoto: '', // API reports may not include photos
      punchOutPhoto: null,
      punchInLocation: record.punchInLocation ?? 'Unknown',
      punchOutTime: punchOutTime,
      punchOutLocation: record.punchOutLocation,
      hoursWorked: record.hoursWorked,
      status: record.status,
    );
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
      // Reload report with custom date range
      if (_useApiData) {
        _loadReport();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final attendance = Provider.of<AttendanceProvider>(context);
    final employees = Provider.of<EmployeeProvider>(context);
    final reportProvider = Provider.of<ReportProvider>(context);
    
    // Use API data if available, otherwise fallback to local data
    final records = _useApiData && reportProvider.hasData
        ? _getApiFilteredRecords(reportProvider)
        : _getFilteredRecords(attendance);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        backgroundColor: AppTheme.backgroundColor,
        actions: [
          IconButton(
            icon: Icon(_useApiData ? Icons.cloud : Icons.storage),
            tooltip: _useApiData ? 'Using API Data' : 'Using Local Data',
            onPressed: () {
              setState(() {
                _useApiData = !_useApiData;
                if (_useApiData) {
                  _loadReport();
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Report',
            onPressed: _loadReport,
          ),
        ],
      ),
      body: reportProvider.isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: AppTheme.primaryColor,
                  ),
                  SizedBox(height: 16),
                  Text('Loading report data...'),
                ],
              ),
            )
          : reportProvider.error != null
              ? ErrorDisplay(
                  error: reportProvider.error!,
                  onRetry: _loadReport,
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // API Status Indicator
                      if (_useApiData && reportProvider.hasData)
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.accentGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppTheme.accentGreen,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: AppTheme.accentGreen,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'API Report Loaded',
                                      style: TextStyle(
                                        color: AppTheme.accentGreen,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (reportProvider.metadata != null)
                                      Text(
                                        'Generated: ${DateFormat('MMM d, y HH:mm').format(DateTime.parse(reportProvider.metadata!.generatedAt))}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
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
            _showExportOptionsDialog(records);
          },
          icon: const Icon(Icons.download, size: 15),
          label:  Text(
            'Export Report', style: Theme.of(context).textTheme.bodySmall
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
          // Reload report with new period
          if (_useApiData) {
            _loadReport();
          }
        }
      },
      selectedColor: AppTheme.primaryColor,
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.backgroundColor : AppTheme.textPrimary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  /// Show export format selection dialog
  void _showExportOptionsDialog(List<Attendance> records) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Attendance Report'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Choose export format for ${records.length} records',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.table_chart, color: AppTheme.accentGreen),
              title: const Text('CSV (Excel Compatible)'),
              subtitle: const Text('Best for spreadsheet analysis'),
              onTap: () {
                Navigator.pop(context);
                _exportData(records, ExportFormat.csv);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: AppTheme.accentRed),
              title: const Text('PDF (Printable)'),
              subtitle: const Text('Best for sharing or printing'),
              onTap: () {
                Navigator.pop(context);
                _exportData(records, ExportFormat.pdf);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.code, color: AppTheme.accentBlue),
              title: const Text('JSON (Developer Friendly)'),
              subtitle: const Text('Best for data processing'),
              onTap: () {
                Navigator.pop(context);
                _exportData(records, ExportFormat.json);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  /// Export data in selected format
  Future<void> _exportData(List<Attendance> records, ExportFormat format) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Exporting data...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      ExportResult result;
      
      if (format == ExportFormat.csv) {
        result = await ExportService.exportToCSV(records);
      } else if (format == ExportFormat.pdf) {
        result = await ExportService.exportToPDF(records);
      } else {
        result = await ExportService.exportToJSON(records);
      }

      // Close loading dialog
      if (mounted) Navigator.pop(context);

      // Show result
      if (result.success && result.filePath != null) {
        _showExportSuccessDialog(result.filePath!, format);
      } else {
        _showErrorSnackBar(result.message);
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) Navigator.pop(context);
      _showErrorSnackBar('Export failed: $e');
    }
  }

  /// Show success dialog with file actions
  void _showExportSuccessDialog(String filePath, ExportFormat format) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: AppTheme.accentGreen,
              size: 28,
            ),
            const SizedBox(width: 12),
            const Text('Export Successful'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'File saved successfully!',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.textSecondary.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'File Location:',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    filePath,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              try {
                await ExportService.openFile(filePath);
              } catch (e) {
                Navigator.pop(context);
                _showErrorSnackBar('Could not open file: $e');
              }
            },
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('Open File'),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  /// Show error snackbar
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.accentRed,
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: AppTheme.backgroundColor,
          onPressed: () {},
        ),
      ),
    );
  }
}

/// Export format enum
enum ExportFormat {
  csv,
  pdf,
  json,
}
