# Report API Integration - Complete Guide

## Overview
This document describes the implementation of the `/api/reports/generate` endpoint integration in the AttendEase app.

## Files Created/Modified

### 1. Model: `lib/models/report_response.dart`
Defines the data structure for API responses:

```dart
class ReportResponse {
  final bool success;
  final ReportData data;
  final String? message;
}

class ReportData {
  final ReportSummary summary;
  final List<ReportRecord> records;
  final ReportMetadata metadata;
}
```

**Key Classes:**
- `ReportResponse` - Root response wrapper
- `ReportData` - Contains summary, records, and metadata
- `ReportSummary` - Overall statistics (total employees, present, absent, late, etc.)
- `ReportRecord` - Individual attendance record for each employee
- `ReportMetadata` - Report generation metadata (period, dates, generator info)

### 2. Service: `lib/services/report_service.dart`
Handles all API communication for reports:

**Methods:**
- `generateReport()` - GET request with query parameters
- `generateReportPost()` - POST request with body parameters
- `downloadReport()` - Download a previously generated report

**Parameters:**
- `startDate` (required) - Start date in ISO format (YYYY-MM-DD)
- `endDate` (required) - End date in ISO format (YYYY-MM-DD)
- `employeeId` (optional) - Filter by specific employee
- `department` (optional) - Filter by department
- `status` (optional) - Filter by status (present, absent, late)

### 3. Provider: `lib/providers/report_provider.dart`
State management for report data:

**Properties:**
- `reportData` - Current report response
- `isLoading` - Loading state indicator
- `error` - Error message if any
- `summary` - Quick access to summary data
- `records` - Quick access to report records
- `metadata` - Quick access to metadata
- `hasData` - Boolean indicating if report has data

**Methods:**
- `generateReport()` - Fetch report using GET
- `generateReportPost()` - Fetch report using POST
- `clearReport()` - Clear current report data

### 4. Screen: `lib/screens/manager/reports_screen.dart`
Updated UI to integrate with the API:

**New Features:**
1. **API Toggle** - Switch between local and API data (cloud icon in app bar)
2. **Auto-refresh** - Automatically loads report on screen init
3. **Period Selection** - Triggers API call when period changes
4. **Loading State** - Shows circular progress indicator while loading
5. **Error Handling** - Displays error message with retry button
6. **API Status Indicator** - Shows when API data is loaded with generation timestamp

**UI Components:**
- AppBar actions: API toggle and refresh buttons
- Loading overlay during data fetch
- Error state with retry option
- Success indicator showing API data loaded
- All existing functionality preserved

### 5. Main App: `lib/main.dart`
Added `ReportProvider` to the provider tree:

```dart
MultiProvider(
  providers: [
    ...
    ChangeNotifierProvider(create: (_) => ReportProvider()),
  ],
)
```

## API Endpoint

### Endpoint
```
POST /api/reports/generate
```

### Request Body
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| startDate | string | Yes | Start date (YYYY-MM-DD) |
| endDate | string | Yes | End date (YYYY-MM-DD) |
| employeeId | string | No | Filter by employee ID |
| department | string | No | Filter by department |
| status | string | No | Filter by status |

### Example Request
```http
POST /api/reports/generate
Content-Type: application/json
Authorization: Bearer <token>

{
  "startDate": "2025-10-17",
  "endDate": "2025-10-17"
}
```

### Expected Response Structure
```json
{
  "success": true,
  "data": {
    "summary": {
      "totalEmployees": 50,
      "presentToday": 45,
      "absentToday": 3,
      "lateToday": 2,
      "onLeave": 0,
      "averageHoursWorked": 8.2,
      "attendanceRate": 90.0
    },
    "records": [
      {
        "employeeId": "emp123",
        "employeeName": "John Doe",
        "email": "john@example.com",
        "department": "Engineering",
        "position": "Developer",
        "date": "2025-10-17",
        "punchInTime": "2025-10-17T09:00:00Z",
        "punchOutTime": "2025-10-17T18:00:00Z",
        "hoursWorked": 9.0,
        "status": "present",
        "punchInLocation": "Office A",
        "punchOutLocation": "Office A",
        "notes": null
      }
    ],
    "metadata": {
      "period": "today",
      "startDate": "2025-10-17",
      "endDate": "2025-10-17",
      "generatedAt": "2025-10-17T14:30:00Z",
      "generatedBy": "admin123",
      "totalRecords": 45
    }
  },
  "message": "Report generated successfully"
}
```

## Usage Guide

### 1. Basic Usage
The screen automatically loads report data when opened:

```dart
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const ReportsScreen()),
);
```

### 2. Toggle Between Local and API Data
- Click the cloud/storage icon in the app bar
- Cloud icon = using API data
- Storage icon = using local data

### 3. Refresh Data
- Click the refresh icon in the app bar
- Or change the period selection (Today, This Week, This Month, Custom)

### 4. Custom Date Range
1. Select "Custom" period chip
2. Choose date range from calendar picker
3. Report automatically loads with selected dates

### 5. Search Functionality
- Use the search bar to filter employees by name
- Works with both local and API data

## Data Flow

```
1. User opens Reports Screen
   ↓
2. initState() triggers _loadReport()
   ↓
3. _loadReport() calls ReportProvider.generateReport()
   ↓
4. ReportProvider calls ReportService.generateReport()
   ↓
5. ReportService makes HTTP GET request via ApiService
   ↓
6. Response parsed into ReportResponse model
   ↓
7. Provider notifies listeners
   ↓
8. UI rebuilds with new data
   ↓
9. Records converted to Attendance model for display
```

## Error Handling

### Network Errors
- Displays error message with details
- Retry button to attempt loading again
- Falls back to local data if toggle is switched

### Invalid Data
- Gracefully handles missing fields with defaults
- Date parsing errors use fallback values
- Empty records show appropriate empty state

### Loading States
- Shows circular progress indicator
- Prevents user interaction during load
- Timeout handled by HTTP client

## Testing

### Manual Testing Steps
1. **Load Default Report**
   - Open Reports screen
   - Verify loading indicator appears
   - Verify data loads successfully

2. **Period Selection**
   - Test "Today" period
   - Test "This Week" period
   - Test "This Month" period
   - Test "Custom" date range

3. **Search Functionality**
   - Enter employee name
   - Verify filtered results
   - Clear search

4. **Toggle Data Source**
   - Switch between API and local data
   - Verify appropriate icon shows
   - Verify data updates

5. **Error Scenarios**
   - Disconnect network
   - Verify error message displays
   - Test retry functionality

6. **Export Functionality**
   - Click "Export CSV" button
   - Verify CSV data includes API records

## Debugging

### Enable Debug Logs
Debug logs are automatically printed in the console:

```
🔍 Generating report with params: {startDate: 2025-10-17, endDate: 2025-10-17}
[API REQUEST] GET http://localhost:3000/v1/api/reports/generate?startDate=2025-10-17&endDate=2025-10-17
[API RESPONSE] Status: 200
✅ Report generated successfully
```

### Common Issues

**Issue: "Connection Refused"**
- Ensure backend server is running
- Check `ApiConstants.baseUrl` matches your backend URL
- For Android emulator, use `10.0.2.2` instead of `localhost`

**Issue: "No data displayed"**
- Check `reportProvider.hasData` is true
- Verify `_useApiData` flag is set correctly
- Check date range is valid

**Issue: "Parse error"**
- Verify API response matches expected structure
- Check date format is ISO 8601 (YYYY-MM-DDTHH:mm:ssZ)
- Ensure all required fields are present

## Performance Considerations

1. **Caching**: Report data is cached in provider until cleared
2. **Pagination**: Consider implementing pagination for large datasets
3. **Date Ranges**: Limit custom date ranges to reasonable periods
4. **Search**: Client-side search - consider server-side for large datasets

## Future Enhancements

1. **Export Options**: Add PDF, Excel export
2. **Filters**: Add department, status filters in UI
3. **Charts**: Add visual charts for summary data
4. **Save Reports**: Ability to save and revisit reports
5. **Share**: Share reports via email or messaging
6. **Offline Support**: Cache reports for offline viewing
7. **Real-time Updates**: WebSocket integration for live data

## API Compatibility

### Supported API Versions
- v1 (current)

### Alternative GET Method
If your API supports GET with query parameters instead of POST:

```dart
await reportProvider.generateReport(
  startDate: startDateStr,
  endDate: endDateStr,
);
```

## Security Considerations

1. **Authentication**: All requests include Bearer token
2. **Authorization**: Only managers can access reports endpoint
3. **Data Privacy**: Employee data filtered by permissions
4. **Rate Limiting**: Consider implementing client-side throttling

## Conclusion

The report API integration is now complete and functional. The implementation:
- ✅ Fetches data from `/api/reports/generate`
- ✅ Handles loading and error states
- ✅ Supports multiple date periods
- ✅ Integrates seamlessly with existing UI
- ✅ Maintains backward compatibility with local data
- ✅ Provides comprehensive error handling
- ✅ Includes debug logging for troubleshooting

The screen is now ready for testing with a live backend API!
