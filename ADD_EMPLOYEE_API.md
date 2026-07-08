# Add Employee API Implementation

This document describes how to use the Add Employee API implementation.

## Overview

The Add Employee API allows administrators to add new employees to the system. The backend automatically generates login credentials and sends them to the employee's email address.

## Files Created

1. **models/add_employee_dto.dart** - Request DTO for adding employee
2. **models/employee.dart** - Employee model with stats
3. **models/employee_response.dart** - API response wrapper
4. **services/employee_service.dart** - Service layer for employee API calls
5. **screens/add_employee_screen.dart** - UI screen for adding employees
6. **providers/employee_provider.dart** - Updated with API integration

## API Endpoint

- **URL**: `${baseUrl}/auth/admin/employees`
- **Method**: POST
- **Authentication**: Required (Bearer token)

## Request Format

```dart
{
  "name": "John Doe",
  "email": "john.doe@example.com",
  "departmentId": "Engineering",
  "employeeId": "EMP001",
  "phone": "1234567890",
  "profileImageUrl": null  // optional
}
```

## Response Format

```dart
{
  "success": true,
  "message": "Credentials sent successfully",
  "data": {
    "id": "68f1dea4f88bb4681d6203f6",
    "email": "john.doe@example.com",
    "name": "John Doe",
    "employeeId": "EMP001",
    "department": "Engineering",
    "position": "Employee",
    "phone": "1234567890",
    "joinDate": "2025-10-17T06:13:56.270Z",
    "profileImageUrl": null,
    "stats": {
      "totalDays": 0,
      "presentDays": 0,
      "lateDays": 0,
      "absentDays": 0,
      "attendanceRate": 0
    }
  }
}
```

## Usage Examples

### 1. Using the Provider (Recommended)

```dart
import 'package:provider/provider.dart';
import 'package:attendease/providers/employee_provider.dart';

// In your widget
final provider = context.read<EmployeeProvider>();

final response = await provider.addEmployeeViaApi(
  name: 'John Doe',
  email: 'john.doe@example.com',
  departmentId: 'Engineering',
  employeeId: 'EMP001',
  phone: '1234567890',
);

if (response != null) {
  print('Employee added: ${response.data.name}');
  print('Message: ${response.message}');
} else {
  print('Error: ${provider.error}');
}
```

### 2. Using the Service Directly

```dart
import 'package:attendease/services/employee_service.dart';
import 'package:attendease/models/add_employee_dto.dart';

try {
  final dto = AddEmployeeDto(
    name: 'John Doe',
    email: 'john.doe@example.com',
    departmentId: 'Engineering',
    employeeId: 'EMP001',
    phone: '1234567890',
  );

  final response = await EmployeeService.addEmployee(dto);
  print('Success: ${response.message}');
  print('Employee: ${response.data.name}');
} catch (e) {
  print('Error: $e');
}
```

### 3. Using the Add Employee Screen

```dart
import 'package:attendease/screens/add_employee_screen.dart';

// Navigate to the screen
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const AddEmployeeScreen(),
  ),
);
```

## Important Notes

1. **Authentication Required**: Ensure the user is authenticated and has an access token set in `ApiService.setAccessToken(token)`.

2. **Email Validation**: The email must be valid as credentials will be sent to this address.

3. **Unique Employee ID**: The `employeeId` should be unique across the organization.

4. **Automatic Credentials**: The backend generates and emails login credentials to the employee. You don't need to provide a password.

5. **Error Handling**: Always handle errors appropriately:
   ```dart
   if (response != null) {
     // Success
   } else {
     // Check provider.error for details
   }
   ```

## Testing

### Test Data Example

```dart
final testEmployee = AddEmployeeDto(
  name: 'Test Employee',
  email: 'test@example.com',
  departmentId: 'Testing',
  employeeId: 'TEST001',
  phone: '9999999999',
  profileImageUrl: null,
);
```

### Manual API Testing (using curl)

```bash
curl -X POST http://localhost:3000/v1/api/auth/admin/employees \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -d '{
    "name": "Test Employee",
    "email": "test@example.com",
    "departmentId": "Testing",
    "employeeId": "TEST001",
    "phone": "9999999999"
  }'
```

## Integration with Existing Code

The implementation maintains backward compatibility with existing database methods. You can use either:

- **API methods** (recommended for production): `addEmployeeViaApi()`, `updateEmployeeViaApi()`, etc.
- **Database methods** (for local/offline): `addEmployee()`, `updateEmployee()`, etc.

## Next Steps

1. Set up authentication and store the access token
2. Update your UI to use the new `AddEmployeeScreen` or create your own
3. Handle success/error states appropriately
4. Test with your backend API

## Troubleshooting

### Common Issues

1. **Connection Refused**: Ensure your backend is running and the `baseUrl` is correct
2. **401 Unauthorized**: Check that you've set the access token with `ApiService.setAccessToken(token)`
3. **Validation Errors**: Verify all required fields are provided and valid
4. **Email Not Sent**: Check your backend email configuration

For more help, check the console logs - all API calls are logged with detailed request/response information.
