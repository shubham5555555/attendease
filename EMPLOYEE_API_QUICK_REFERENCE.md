# Employee API Quick Reference

## 📋 Quick Access Guide

### API Endpoints

| Action | Method | Endpoint | Usage |
|--------|--------|----------|-------|
| **Add** | POST | `/admin/add-user` | Create new employee |
| **List** | GET | `/employees/?page=1&limit=20` | Get all employees |
| **Detail** | GET | `/employees/{id}` | Get employee + stats |
| **Edit** | PUT | `/employees/edit/{id}` | Update employee |
| **Delete** | DELETE | `/employees/delete/{id}` | Remove employee |

### Base URL by Platform

```dart
// Android Emulator
http://10.0.2.2:3000/v1/api

// iOS Simulator / Web / Desktop
http://localhost:3000/v1/api
```

## 🚀 Quick Implementation

### Fetch Employees
```dart
final provider = Provider.of<EmployeeProvider>(context);
await provider.fetchEmployeesFromApi();
final employees = provider.employeeList;
```

### Add Employee
```dart
await provider.addEmployeeViaApi(
  name: 'John Doe',
  email: 'john@example.com',
  departmentId: 'dept123',
  employeeId: 'EMP001',
  phone: '1234567890',
);
```

### Update Employee
```dart
await provider.updateEmployeeViaApi(
  'employeeId123',
  {
    'name': 'Jane Smith',
    'position': 'Team Lead',
    'status': 'active',
  },
);
```

### Delete Employee
```dart
final success = await provider.deleteEmployeeViaApi('employeeId123');
```

## 📁 Key Files

### Models
- `add_employee_dto.dart` - Request DTO
- `employee_list_response.dart` - List response
- `employee_detail_response.dart` - Detail response

### Services
- `employee_service.dart` - API calls

### Widgets
- `employee_list_item.dart` - List item
- `api_employee_detail_dialog.dart` - Detail dialog
- `edit_api_employee_dialog.dart` - Edit dialog
- `add_employee_dialog.dart` - Add dialog

### Core
- `api_constants.dart` - Endpoints
- `api_service.dart` - HTTP client
- `employee_provider.dart` - State management

## 🎨 UI Components

### EmployeesScreen
```dart
// Shows list of employees from API
// Pull-to-refresh supported
// Search/filter functionality
// Floating action button to add employee
```

### ApiEmployeeDetailDialog
```dart
// Shows detailed employee info
// Displays attendance statistics
// Edit button → Opens edit dialog
// Delete button → Confirms and deletes
```

### EditApiEmployeeDialog
```dart
// Pre-filled form with employee data
// Validates all fields
// Updates employee on submit
// Shows success/error messages
```

## ⚡ Common Patterns

### Show Loading
```dart
if (provider.isLoading) {
  return CircularProgressIndicator();
}
```

### Handle Errors
```dart
if (provider.error != null) {
  return Text('Error: ${provider.error}');
}
```

### Show Employee Detail
```dart
showDialog(
  context: context,
  builder: (context) => ApiEmployeeDetailDialog(
    employeeId: employee.id,
    employeeName: employee.name,
  ),
);
```

### Refresh List
```dart
await provider.fetchEmployeesFromApi();
```

## 🔑 Status Values

- `active` → Green badge
- `inactive` → Grey badge
- `suspended` → Orange badge

## 📊 Attendance Stats

```dart
employee.stats.totalDays      // Total days worked
employee.stats.presentDays    // Days present
employee.stats.lateDays       // Days late
employee.stats.absentDays     // Days absent
employee.stats.attendanceRate // Percentage
```

## 🛠️ Debugging

### Check API Logs
```bash
# Look for these in console:
[API REQUEST] GET http://...
[API RESPONSE] Status: 200
```

### Common Errors
- `401` → Token expired, re-login
- `404` → Employee not found
- `409` → Duplicate email/ID
- `422` → Invalid data

## 📝 Field Validation

### Required Fields
- ✅ Name
- ✅ Email (must be valid)
- ✅ Employee ID
- ✅ Department
- ✅ Position
- ✅ Phone

### Optional Fields
- ⭕ Profile Image URL
- ⭕ Status (defaults to 'active')

## 🔄 State Updates

When an employee is:
- **Added** → List refreshes automatically
- **Edited** → Detail refreshes, list updates
- **Deleted** → Removed from list, dialog closes

## 🎯 Best Practices

1. **Always use Provider** for state management
2. **Handle loading states** with indicators
3. **Show error messages** to users
4. **Validate forms** before submission
5. **Confirm destructive actions** (delete)
6. **Refresh lists** after changes
7. **Log API calls** for debugging

## 📱 Platform Notes

### Android
- Use `10.0.2.2` for emulator
- Cleartext traffic enabled
- Network security config applied

### iOS/Web/Desktop
- Use `localhost`
- No special config needed

## 🧪 Testing Steps

1. ✅ Open Employees screen
2. ✅ Verify list loads
3. ✅ Add new employee
4. ✅ View employee details
5. ✅ Edit employee info
6. ✅ Delete employee
7. ✅ Test error cases

## 📚 Documentation

- `EMPLOYEE_API_COMPLETE_SUMMARY.md` - Full overview
- `EMPLOYEE_EDIT_DELETE_API.md` - Edit/delete details
- `EMPLOYEE_DETAIL_API.md` - Detail dialog
- `EMPLOYEE_LIST_API.md` - List functionality
- `ADD_EMPLOYEE_API.md` - Add employee

## ⚙️ Configuration

```dart
// api_constants.dart
static String get baseUrl { /* platform-aware */ }
static const String addEmployeee = 'admin/add-user';
static const String adminGetEmployeeBy = 'employees/';
static const String adminUpdateEmployee = 'employees/{employeeId}';
static const String DeleteEmployee = 'employees/delete/{employeeId}';
```

## 🎁 Features Summary

✅ Full CRUD operations
✅ Platform-aware URLs
✅ Loading & error states
✅ Form validation
✅ Confirmation dialogs
✅ Auto-refresh
✅ Attendance stats
✅ Profile images
✅ Status badges
✅ Pagination support

---

**Quick Links:**
- Main Summary: `EMPLOYEE_API_COMPLETE_SUMMARY.md`
- Backend API: `http://10.0.2.2:3000/v1/api` (Android)
- Frontend: `/lib/screens/manager/employees_screen.dart`

**Status**: ✅ Production Ready
