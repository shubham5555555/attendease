# Attendance Report Export Feature

## Overview
The export feature allows managers to download attendance reports in multiple formats (CSV and JSON) directly to their device.

## Features

### Export Formats
1. **CSV (Excel Compatible)**
   - Best for spreadsheet analysis in Excel, Google Sheets, etc.
   - Includes headers: Employee Name, Employee ID, Date, Punch In Time, Punch Out Time, Hours Worked, Status, Locations
   - Comma-separated values format

2. **JSON (Developer Friendly)**
   - Best for data processing and integration with other systems
   - Structured data with export metadata
   - Includes timestamp and record count

### How It Works

#### User Flow
1. **Navigate to Reports Screen**
   - Manager dashboard → Reports tab
   - Select date range (Today, This Week, This Month, or Custom)

2. **Click "Export Report" Button**
   - Located in the top-right section of the screen
   - Only visible when there are attendance records to export

3. **Choose Export Format**
   - Dialog appears with two options:
     - CSV (Excel Compatible) - for spreadsheet analysis
     - JSON (Developer Friendly) - for data processing

4. **File is Saved**
   - Loading indicator shows while exporting
   - File is saved to device storage:
     - **Android**: `/storage/emulated/0/Download/` (Downloads folder)
     - **iOS**: App Documents directory
   - Filename format: `attendance_report_YYYYMMDD_HHMMSS.csv` or `.json`

5. **Success Dialog**
   - Shows file location path
   - "Open File" button to immediately open the exported file
   - "Close" button to dismiss

## Technical Implementation

### Key Files

#### 1. `lib/services/export_service.dart`
Export service handling file generation and storage:

```dart
class ExportService {
  // Export to CSV format
  static Future<ExportResult> exportToCSV(List<Attendance> records)
  
  // Export to JSON format
  static Future<ExportResult> exportToJSON(List<Attendance> records)
  
  // Open exported file with default app
  static Future<void> openFile(String filePath)
}
```

**Key Methods:**
- `_generateCSVData()` - Converts attendance records to CSV format
- `_generateJSONData()` - Converts attendance records to JSON format
- `_saveToDevice()` - Handles file saving on mobile/desktop
- `_downloadForWeb()` - Placeholder for web download (requires dart:html)

#### 2. `lib/screens/manager/reports_screen.dart`
Updated reports screen with export dialog:

**New Methods:**
- `_showExportOptionsDialog()` - Shows format selection dialog
- `_exportData()` - Handles export process with loading indicator
- `_showExportSuccessDialog()` - Shows success message with file actions
- `_showErrorSnackBar()` - Shows error messages

### Data Structure

#### CSV Format
```csv
Employee Name,Employee ID,Date,Punch In Time,Punch Out Time,Hours Worked,Status,Punch In Location,Punch Out Location
John Doe,emp_001,2025-10-18,09:00:00,17:30:00,8.50,Present,Office Main Gate,Office Main Gate
Jane Smith,emp_002,2025-10-18,08:45:00,N/A,N/A,Absent,Remote Location,N/A
```

#### JSON Format
```json
{
  "exportDate": "2025-10-18T14:30:00.000Z",
  "totalRecords": 2,
  "records": [
    {
      "employeeName": "John Doe",
      "employeeId": "emp_001",
      "date": "2025-10-18",
      "punchInTime": "09:00:00",
      "punchOutTime": "17:30:00",
      "hoursWorked": 8.5,
      "status": "Present",
      "punchInLocation": "Office Main Gate",
      "punchOutLocation": "Office Main Gate"
    }
  ]
}
```

## Permissions

### Android
Required permissions added to `AndroidManifest.xml`:
```xml
<!-- Storage permissions for file export -->
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" 
    android:maxSdkVersion="32"/>
<uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE"
    android:minSdkVersion="30"/>
```

**Permission Handling:**
- Android < 11: `WRITE_EXTERNAL_STORAGE` permission requested
- Android ≥ 11: `MANAGE_EXTERNAL_STORAGE` permission requested (for Downloads folder access)
- Graceful fallback to app-specific directory if permission denied

### iOS
No additional permissions required - files saved to app documents directory

## Dependencies

### Added Packages in `pubspec.yaml`:
```yaml
# File handling & Export
csv: ^6.0.0                    # CSV file generation
permission_handler: ^11.0.1    # Storage permission handling
open_filex: ^4.3.4            # Open files with default app
```

### Installation:
```bash
flutter pub get
```

## Error Handling

### Common Issues & Solutions

1. **Storage Permission Denied**
   - Error: "Storage permission denied"
   - Solution: User must grant storage permission in app settings
   - App provides clear error message

2. **Cannot Access Storage Directory**
   - Error: "Could not access storage directory"
   - Solution: Falls back to app-specific directory
   - File still saved but may be harder to find

3. **File Cannot Be Opened**
   - Error: "Could not open file"
   - Solution: User can manually navigate to file using file manager
   - File path shown in success dialog for manual access

## Platform Support

| Platform | Status | Storage Location |
|----------|--------|------------------|
| Android  | ✅ Supported | `/storage/emulated/0/Download/` |
| iOS      | ✅ Supported | App Documents directory |
| Web      | ⚠️ Partial | Requires dart:html implementation |
| Desktop  | ✅ Supported | Downloads or Documents folder |

## Future Enhancements

### Potential Improvements:
1. **PDF Export** - Generate PDF reports with charts and formatting
2. **Email Integration** - Send exported files via email directly
3. **Cloud Upload** - Upload to Google Drive, Dropbox, etc.
4. **Scheduled Exports** - Automatic daily/weekly report generation
5. **Custom Templates** - Allow managers to create custom export templates
6. **Web Support** - Full implementation of web download using dart:html

## Usage Example

```dart
// In reports_screen.dart
void _showExportOptionsDialog(List<Attendance> records) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Export Attendance Report'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.table_chart),
            title: const Text('CSV (Excel Compatible)'),
            onTap: () {
              Navigator.pop(context);
              _exportData(records, ExportFormat.csv);
            },
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('JSON (Developer Friendly)'),
            onTap: () {
              Navigator.pop(context);
              _exportData(records, ExportFormat.json);
            },
          ),
        ],
      ),
    ),
  );
}
```

## Testing

### Test Scenarios:
1. ✅ Export with no records (button should not appear)
2. ✅ Export with single record
3. ✅ Export with multiple records
4. ✅ Export on different date ranges
5. ✅ Cancel export dialog
6. ✅ Open file after export
7. ✅ Export with permission denied
8. ✅ Export with storage full

### Test on Different Devices:
- Android 11+ (scoped storage)
- Android < 11 (legacy storage)
- iOS devices
- Different file managers

## Troubleshooting

### Debug Mode
To see detailed export logs, check console for:
- File path where file is saved
- Permission request results
- Export errors with stack traces

### Manual File Access
If "Open File" doesn't work:
1. Open device File Manager
2. Navigate to Downloads folder (Android) or Files app (iOS)
3. Look for file: `attendance_report_YYYYMMDD_HHMMSS.csv` or `.json`
4. Tap to open with appropriate app (Excel, Sheets, text editor, etc.)

## API Integration
The export feature works with both:
- **API Data**: Reports generated from backend API (`/api/reports/generate`)
- **Local Data**: Filtered attendance records from provider

The export service is agnostic to data source - it simply takes a `List<Attendance>` and exports it.
