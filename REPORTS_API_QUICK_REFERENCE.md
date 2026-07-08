# Reports API - Quick Reference

## API Endpoint
```
POST /api/reports/generate
```

## Request Format

### Headers
```http
Content-Type: application/json
Authorization: Bearer <access_token>
```

### Request Body
```json
{
    "startDate": "2025-10-17", 
    "endDate": "2025-10-17"
}
```

### Optional Parameters
```json
{
    "startDate": "2025-10-17",
    "endDate": "2025-10-17",
    "employeeId": "emp123",      // Optional: Filter by specific employee
    "department": "Engineering",  // Optional: Filter by department
    "status": "present"           // Optional: Filter by status (present, absent, late)
}
```

## Response Format

### Success Response (200 OK)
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

### Error Response (4xx, 5xx)
```json
{
  "success": false,
  "error": {
    "message": "Invalid date range",
    "code": "INVALID_DATE_RANGE"
  }
}
```

## Date Format
- All dates must be in **ISO 8601 format**: `YYYY-MM-DD`
- Example: `2025-10-17`

## How It Works in the App

1. **User selects period** (Today, This Week, This Month, Custom)
2. **App formats dates** to `YYYY-MM-DD`
3. **POST request sent** with JSON body:
   ```json
   {
       "startDate": "2025-10-17",
       "endDate": "2025-10-17"
   }
   ```
4. **Response received** and parsed into `ReportResponse` model
5. **UI updates** with report data

## Implementation Location

### Service Method (Primary)
```dart
// lib/services/report_service.dart
ReportService.generateReportPost(
  startDate: "2025-10-17",
  endDate: "2025-10-17",
)
```

### Provider Method
```dart
// lib/providers/report_provider.dart
reportProvider.generateReportPost(
  startDate: "2025-10-17",
  endDate: "2025-10-17",
)
```

### Screen Usage
```dart
// lib/screens/manager/reports_screen.dart
// Automatically called on screen load and period change
await reportProvider.generateReportPost(
  startDate: startDateStr,
  endDate: endDateStr,
);
```

## Example Request in Terminal (curl)
```bash
curl -X POST http://localhost:3000/v1/api/reports/generate \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -d '{
    "startDate": "2025-10-17",
    "endDate": "2025-10-17"
  }'
```

## Debug Output
When the API is called, you'll see logs like:
```
🔍 Generating report (POST) with body: {startDate: 2025-10-17, endDate: 2025-10-17}
[API REQUEST] POST http://localhost:3000/v1/api/reports/generate
[API REQUEST] Headers: {Content-Type: application/json, Authorization: Bearer ...}
[API REQUEST] Body: {"startDate":"2025-10-17","endDate":"2025-10-17"}
[API RESPONSE] Status: 200
[API RESPONSE] Body: {"success":true,"data":{...}}
✅ Report generated successfully
```

## Status Codes
- **200 OK**: Report generated successfully
- **400 Bad Request**: Invalid date format or missing required fields
- **401 Unauthorized**: Invalid or missing access token
- **403 Forbidden**: User doesn't have permission to access reports
- **404 Not Found**: Endpoint not found
- **500 Internal Server Error**: Server error

## Testing Tips

1. **Check backend is running**: `curl http://localhost:3000/health`
2. **Verify token is set**: Check `ApiService._accessToken` is not null
3. **Check date format**: Must be `YYYY-MM-DD`
4. **Watch console logs**: Enable debug mode to see API requests/responses
5. **Test with Postman**: Use the curl example above

## Notes
- ✅ Uses **POST** method with JSON body (not GET with query params)
- ✅ Body format: `{ "startDate": "YYYY-MM-DD", "endDate": "YYYY-MM-DD" }`
- ✅ Automatically includes authorization header
- ✅ Gracefully handles errors with user-friendly messages
- ✅ Loading states and retry functionality built-in
