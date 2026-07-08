# Reports API Flow Diagram

## Request Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│                        REPORTS SCREEN UI                             │
│  ┌────────┐  ┌──────────┐  ┌───────────┐  ┌────────┐              │
│  │ Today  │  │This Week │  │This Month │  │ Custom │              │
│  └────────┘  └──────────┘  └───────────┘  └────────┘              │
└──────────────────────────┬──────────────────────────────────────────┘
                           │ User selects period
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    _loadReport() Method                              │
│  • Calculates start/end dates based on period                       │
│  • Formats dates to YYYY-MM-DD                                       │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│              ReportProvider.generateReportPost()                     │
│  • Sets loading state = true                                         │
│  • Calls ReportService                                               │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│             ReportService.generateReportPost()                       │
│  • Builds URL: baseUrl + /reports/generate                          │
│  • Creates body: { "startDate": "...", "endDate": "..." }          │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    ApiService.post()                                 │
│  • Adds Authorization header with Bearer token                      │
│  • Sets Content-Type: application/json                              │
│  • Sends HTTP POST request                                          │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      BACKEND API                                     │
│              POST /v1/api/reports/generate                           │
│                                                                      │
│  Request:                                                            │
│  {                                                                   │
│    "startDate": "2025-10-17",                                       │
│    "endDate": "2025-10-17"                                          │
│  }                                                                   │
└──────────────────────────┬──────────────────────────────────────────┘
                           │ Processes request
                           │ Queries database
                           │ Aggregates data
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      BACKEND RESPONSE                                │
│  Status: 200 OK                                                      │
│  {                                                                   │
│    "success": true,                                                  │
│    "data": {                                                         │
│      "summary": { ... },                                             │
│      "records": [ ... ],                                             │
│      "metadata": { ... }                                             │
│    }                                                                 │
│  }                                                                   │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│                  ApiService._handleResponse()                        │
│  • Checks status code (200 = success)                               │
│  • Parses JSON response                                              │
│  • Returns Map<String, dynamic>                                      │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│            ReportResponse.fromJson(response)                         │
│  • Converts JSON to ReportResponse model                             │
│  • Parses summary, records, metadata                                 │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│              ReportProvider (State Update)                           │
│  • Stores reportData                                                 │
│  • Sets loading = false                                              │
│  • Calls notifyListeners()                                           │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    UI REBUILDS                                       │
│  • Consumer<ReportProvider> receives update                          │
│  • Calls _getApiFilteredRecords()                                    │
│  • Converts ReportRecord → Attendance                                │
│  • Displays data in table                                            │
└─────────────────────────────────────────────────────────────────────┘
```

## Error Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│                    API Call Fails                                    │
│  (Network error, 4xx, 5xx, etc.)                                    │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│              ApiService._handleResponse()                            │
│  • Status code >= 400                                                │
│  • Throws HttpException with error message                           │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│              ReportProvider (catch block)                            │
│  • Catches exception                                                 │
│  • Sets error = e.toString()                                         │
│  • Sets loading = false                                              │
│  • Calls notifyListeners()                                           │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    UI Shows Error State                              │
│  ┌────────────────────────────────────────────────────┐             │
│  │  ⚠️  Error loading report                           │             │
│  │                                                     │             │
│  │  [Error message details]                           │             │
│  │                                                     │             │
│  │            [Retry Button]                          │             │
│  └────────────────────────────────────────────────────┘             │
└─────────────────────────────────────────────────────────────────────┘
```

## Data Structure Flow

```
Backend JSON Response
        │
        ▼
┌─────────────────────┐
│  ReportResponse     │
│  ├─ success         │
│  ├─ message         │
│  └─ data            │
└─────────┬───────────┘
          │
          ▼
┌─────────────────────┐
│  ReportData         │
│  ├─ summary         │
│  ├─ records[]       │
│  └─ metadata        │
└─────────┬───────────┘
          │
          ├─────────────────────────────────┐
          │                                 │
          ▼                                 ▼
┌──────────────────────┐        ┌──────────────────────┐
│  ReportSummary       │        │  ReportRecord[]      │
│  ├─ totalEmployees   │        │  ├─ employeeId       │
│  ├─ presentToday     │        │  ├─ employeeName     │
│  ├─ absentToday      │        │  ├─ date             │
│  ├─ lateToday        │        │  ├─ punchInTime      │
│  ├─ onLeave          │        │  ├─ punchOutTime     │
│  ├─ avgHoursWorked   │        │  ├─ hoursWorked      │
│  └─ attendanceRate   │        │  ├─ status           │
└──────────────────────┘        │  └─ location         │
                                └──────────┬───────────┘
                                           │
                                           ▼
                              ┌────────────────────────┐
                              │ Convert to Attendance  │
                              │ (for UI compatibility) │
                              └────────────────────────┘
                                           │
                                           ▼
                              ┌────────────────────────┐
                              │ Display in Table       │
                              │ AttendanceReportTable  │
                              └────────────────────────┘
```

## Key Components

### 1. Models (`lib/models/report_response.dart`)
```
ReportResponse → ReportData → ReportSummary
                           → ReportRecord[]
                           → ReportMetadata
```

### 2. Service (`lib/services/report_service.dart`)
```
generateReportPost() → POST request with JSON body
```

### 3. Provider (`lib/providers/report_provider.dart`)
```
State Management: loading, error, reportData
Methods: generateReportPost(), clearReport()
Getters: summary, records, metadata, hasData
```

### 4. Screen (`lib/screens/manager/reports_screen.dart`)
```
UI Components: Period selector, Search, Table
API Integration: _loadReport(), _getApiFilteredRecords()
Error Handling: Loading state, Error state, Success state
```

## Request Body Format

### Basic Request
```json
{
    "startDate": "2025-10-17",
    "endDate": "2025-10-17"
}
```

### With Filters
```json
{
    "startDate": "2025-10-01",
    "endDate": "2025-10-31",
    "employeeId": "emp123",
    "department": "Engineering",
    "status": "present"
}
```

## Period Calculation

| Period | Start Date Calculation | End Date |
|--------|------------------------|----------|
| **Today** | `DateTime(now.year, now.month, now.day)` | Same day 23:59:59 |
| **This Week** | `now.subtract(Duration(days: now.weekday - 1))` | Current date |
| **This Month** | `DateTime(now.year, now.month, 1)` | Current date |
| **Custom** | User selected | User selected |

All dates formatted as: `DateFormat('yyyy-MM-dd').format(date)`

## State Management

```
┌─────────────────────────────────────────────────────┐
│            ReportProvider States                     │
├─────────────────────────────────────────────────────┤
│                                                      │
│  IDLE          → No data loaded yet                  │
│  LOADING       → isLoading = true                    │
│  SUCCESS       → hasData = true, error = null        │
│  ERROR         → error != null                       │
│                                                      │
└─────────────────────────────────────────────────────┘

State Transitions:
  IDLE → [generateReportPost] → LOADING
  LOADING → [success] → SUCCESS
  LOADING → [error] → ERROR
  ERROR → [retry] → LOADING
  SUCCESS → [clearReport] → IDLE
```

## Debug Logs Example

```
🔍 Generating report (POST) with body: {startDate: 2025-10-17, endDate: 2025-10-17}
[API REQUEST] POST http://localhost:3000/v1/api/reports/generate
[API REQUEST] Headers: {Content-Type: application/json, Authorization: Bearer eyJ...}
[API REQUEST] Body: {"startDate":"2025-10-17","endDate":"2025-10-17"}
[API RESPONSE] Status: 200
[API RESPONSE] Body: {"success":true,"data":{"summary":{...},"records":[...]}}
✅ Report generated successfully
```

## Summary

✅ **Method**: POST (not GET)
✅ **Body**: JSON with startDate and endDate
✅ **Format**: YYYY-MM-DD
✅ **Auth**: Bearer token in Authorization header
✅ **Response**: ReportResponse with summary, records, and metadata
✅ **States**: Loading, Success, Error with retry
✅ **UI**: Seamless integration with existing table view
