# Employee Search & Filter Implementation

## Overview
Implemented API-based search and department filtering functionality for the Employees screen, following the API specification.

## Changes Made

### 1. Employee Service (`lib/services/employee_service.dart`)
Updated `getAllEmployees()` method to support additional query parameters:
- **search**: Search employees by name, email, or employee ID
- **department**: Filter employees by department

```dart
static Future<EmployeeListResponse> getAllEmployees({
  int page = 1,
  int limit = 20,
  String? search,
  String? department,
}) async
```

The method dynamically builds query parameters and only includes `search` and `department` if they have values.

### 2. Employee Provider (`lib/providers/employee_provider.dart`)
Updated `fetchEmployeesFromApi()` method to accept and pass search/filter parameters:
- **search**: Optional search query
- **department**: Optional department filter

```dart
Future<void> fetchEmployeesFromApi({
  int page = 1, 
  int limit = 20,
  String? search,
  String? department,
}) async
```

### 3. Employees Screen (`lib/screens/manager/employees_screen.dart`)
Enhanced the UI with:

#### New Features:
1. **Department Filter Dropdown**
   - Filter employees by department
   - Options: All Departments, Engineering, Marketing, Sales, HR, Finance, Operations, Customer Support
   - Triggers API call on selection change

2. **Optimized Search**
   - Search debouncing (500ms delay) to reduce API calls
   - Searches across name, email, and employee ID (server-side)
   - Clear button to reset search

3. **Server-Side Filtering**
   - Removed local filtering logic
   - All filtering now done via API calls
   - More efficient for large datasets

#### Key Methods:
```dart
void _onSearchChanged(String value) {
  // Debounced search - waits 500ms before triggering API call
}

void _onDepartmentChanged(String? department) {
  // Immediate API call on department change
}

Future<void> _loadEmployees() async {
  // Calls API with current search and department filters
}
```

## API Integration

### Endpoint
```
GET /v1/api/employees
```

### Query Parameters
| Parameter | Type | Description |
|-----------|------|-------------|
| search | string | Search query (name, email, employeeId) |
| department | string | Filter by department |
| limit | number | Items per page (default: 20) |
| page | number | Page number (default: 1) |

### Example Request
```http
GET https://parenterally-autopsical-leoma.ngrok-free.dev/v1/api/employees?search=shubham&department=Engineering&limit=20&page=1
Authorization: Bearer <token>
```

### Response Format
```json
{
  "success": true,
  "employees": [
    {
      "id": "...",
      "name": "...",
      "email": "...",
      "department": "...",
      "position": "...",
      // ... other fields
    }
  ],
  "pagination": {
    "currentPage": 1,
    "totalPages": 5,
    "totalItems": 100,
    "itemsPerPage": 20
  }
}
```

## Usage

### Search Functionality
1. User types in the search bar
2. After 500ms delay (debounce), API call is triggered
3. Results are filtered server-side by name, email, or employee ID
4. UI updates with filtered results

### Department Filter
1. User selects department from dropdown
2. API call is triggered immediately
3. Results are filtered server-side by department
4. UI updates with filtered results

### Combined Filters
Both search and department filters can be used together:
- Search for "john" in "Engineering" department
- API handles the combined filtering

## Benefits

1. **Performance**: Server-side filtering is more efficient for large datasets
2. **Reduced Network Traffic**: Debounced search reduces unnecessary API calls
3. **Scalability**: Works well even with thousands of employees
4. **Consistency**: Same filtering logic across all clients
5. **Real-time**: Always shows latest data from server

## Testing

To test the implementation:

1. **Search Test**:
   - Type a name/email in the search bar
   - Verify results appear after 500ms
   - Clear search and verify all employees appear

2. **Department Filter Test**:
   - Select different departments from dropdown
   - Verify only employees from selected department appear
   - Select "All Departments" to show all

3. **Combined Filter Test**:
   - Select a department
   - Enter a search query
   - Verify both filters are applied

4. **Pull to Refresh**:
   - Pull down on the list to refresh
   - Verify filters are maintained after refresh

## Dependencies

- `provider`: State management
- `http`: API calls (via ApiService)
- No additional packages required

## Notes

- Authentication token is automatically included in API calls via ApiService
- Pagination support is built-in but not yet implemented in UI
- Department list can be customized in `_departments` array
- Search is case-insensitive (handled by backend)
