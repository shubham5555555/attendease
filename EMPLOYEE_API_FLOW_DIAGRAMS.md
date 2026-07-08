# Employee API Flow Diagrams

## 📊 Complete CRUD Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│                          User Interface                              │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────┐  ┌──────────┐    │
│  │  Employees  │  │   Employee   │  │   Edit   │  │  Delete  │    │
│  │   Screen    │→→│    Detail    │→→│  Dialog  │  │  Dialog  │    │
│  │  (List)     │  │   Dialog     │  │          │  │          │    │
│  └─────────────┘  └──────────────┘  └──────────┘  └──────────┘    │
│        ↓                  ↓                ↓             ↓           │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │          Add Employee Dialog (Floating Button)              │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                       │
└───────────────────────────────────────┬───────────────────────────────┘
                                        │
                                        ↓
┌─────────────────────────────────────────────────────────────────────┐
│                      EmployeeProvider                                │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  fetchEmployeesFromApi()     →  GET /employees/                     │
│  addEmployeeViaApi()         →  POST /admin/add-user                │
│  updateEmployeeViaApi()      →  PUT /employees/{id}                 │
│  deleteEmployeeViaApi()      →  DELETE /employees/delete/{id}       │
│  getEmployeeDetails()        →  GET /employees/{id}                 │
│                                                                       │
│  State: _employeeList, _pagination, _isLoading, _error              │
│                                                                       │
└───────────────────────────────────┬───────────────────────────────────┘
                                    │
                                    ↓
┌─────────────────────────────────────────────────────────────────────┐
│                      EmployeeService                                 │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  getAllEmployees()      →  Format URL + params                      │
│  addEmployee()          →  Format DTO                                │
│  updateEmployee()       →  Format updates                            │
│  deleteEmployee()       →  Format request                            │
│  getEmployeeDetails()   →  Format URL                                │
│                                                                       │
└───────────────────────────────────┬───────────────────────────────────┘
                                    │
                                    ↓
┌─────────────────────────────────────────────────────────────────────┐
│                         ApiService                                   │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  get()     →  http.get()    + logging + error handling              │
│  post()    →  http.post()   + logging + error handling              │
│  put()     →  http.put()    + logging + error handling              │
│  delete()  →  http.delete() + logging + error handling              │
│                                                                       │
│  Headers: Authorization: Bearer {token}                              │
│          Content-Type: application/json                              │
│                                                                       │
└───────────────────────────────────┬───────────────────────────────────┘
                                    │
                                    ↓
┌─────────────────────────────────────────────────────────────────────┐
│                     Backend REST API                                 │
│                http://10.0.2.2:3000/v1/api                          │
└─────────────────────────────────────────────────────────────────────┘
```

## 🔄 Add Employee Flow

```
User clicks (+) button
       │
       ↓
AddEmployeeDialog opens
       │
       ↓
User fills form:
  - Name
  - Email
  - Employee ID (auto-generated)
  - Department
  - Position
  - Phone
       │
       ↓
Clicks "Add Employee"
       │
       ↓
Validation runs
       │
   ✓ Pass → Continue
   ✗ Fail → Show errors
       │
       ↓
Provider.addEmployeeViaApi()
       │
       ↓
EmployeeService.addEmployee(dto)
       │
       ↓
ApiService.post('/admin/add-user', data)
       │
       ↓
Backend processes:
  - Validates data
  - Generates password
  - Creates employee
  - Sends email with credentials
       │
       ↓
Response returned
       │
   ✓ Success (200)
   │   │
   │   ↓
   │   Employee added to local list
   │   │
   │   ↓
   │   Success message shown
   │   │
   │   ↓
   │   Dialog closes
   │   │
   │   ↓
   │   List refreshes
   │
   ✗ Error (4xx/5xx)
       │
       ↓
       Error message shown
       │
       ↓
       User can retry
```

## 📋 List Employees Flow

```
EmployeesScreen loads
       │
       ↓
Provider.fetchEmployeesFromApi()
       │
       ↓
Shows loading indicator
       │
       ↓
EmployeeService.getAllEmployees(page, limit)
       │
       ↓
ApiService.get('/employees/?page=1&limit=20')
       │
       ↓
Backend returns:
  - List of employees
  - Pagination info
       │
       ↓
Response parsed into:
  - List<ApiEmployee>
  - Pagination object
       │
       ↓
Provider updates state:
  - _employeeList = employees
  - _pagination = pagination
  - _isLoading = false
       │
       ↓
UI rebuilds with data
       │
       ↓
ListView.builder() displays:
  - EmployeeListItem for each employee
  - Profile picture or initials
  - Name, position, status badge
  - Employee ID, phone
       │
       ↓
User can:
  - Tap to view details
  - Pull to refresh
  - Search/filter
  - Add new employee (+)
```

## 👁️ View Employee Detail Flow

```
User taps employee in list
       │
       ↓
ApiEmployeeDetailDialog opens
       │
       ↓
Shows loading indicator
       │
       ↓
EmployeeService.getEmployeeDetails(employeeId)
       │
       ↓
ApiService.get('/employees/{id}')
       │
       ↓
Backend returns:
  - Employee info
  - Attendance stats
       │
       ↓
Response parsed into EmployeeDetail
       │
       ↓
Dialog displays:
  ┌─────────────────────────────────┐
  │ Header:                          │
  │  - Profile picture               │
  │  - Name + Status badge           │
  │  - Position                      │
  ├─────────────────────────────────┤
  │ Employee Information:            │
  │  - Email                         │
  │  - Employee ID                   │
  │  - Department                    │
  │  - Position                      │
  │  - Phone                         │
  │  - Join Date                     │
  ├─────────────────────────────────┤
  │ Attendance Statistics:           │
  │  - Total Days                    │
  │  - Present Days                  │
  │  - Late Days                     │
  │  - Absent Days                   │
  │  - Attendance Rate %             │
  ├─────────────────────────────────┤
  │ Actions:                         │
  │  [Delete]  [Edit]                │
  └─────────────────────────────────┘
       │
       ↓
User can:
  - Click Edit → EditApiEmployeeDialog
  - Click Delete → Confirmation → Delete
  - Click Close → Back to list
```

## ✏️ Edit Employee Flow

```
User clicks "Edit" in detail dialog
       │
       ↓
EditApiEmployeeDialog opens
       │
       ↓
Form pre-filled with:
  - Name
  - Email
  - Employee ID
  - Department
  - Position
  - Phone
  - Status (dropdown)
       │
       ↓
User modifies fields
       │
       ↓
Clicks "Update"
       │
       ↓
Validation runs
       │
   ✓ Pass → Continue
   ✗ Fail → Show errors
       │
       ↓
Provider.updateEmployeeViaApi(id, updates)
       │
       ↓
EmployeeService.updateEmployee(id, updates)
       │
       ↓
ApiService.put('/employees/{id}', updates)
       │
       ↓
Backend processes:
  - Validates data
  - Updates employee record
  - Returns updated employee
       │
       ↓
Response returned
       │
   ✓ Success (200)
   │   │
   │   ↓
   │   Employee updated in:
   │   - _apiEmployees list
   │   - _employeeList
   │   │
   │   ↓
   │   Success message shown
   │   │
   │   ↓
   │   Edit dialog closes
   │   │
   │   ↓
   │   Detail dialog refreshes
   │   │
   │   ↓
   │   Shows updated info
   │
   ✗ Error (4xx/5xx)
       │
       ↓
       Error message shown
       │
       ↓
       User can retry
```

## 🗑️ Delete Employee Flow

```
User clicks "Delete" in detail dialog
       │
       ↓
Confirmation dialog shows:
  "Are you sure you want to delete
   {employee name}? This action
   cannot be undone."
       │
       ├─→ Cancel → Nothing happens
       │
       ├─→ Delete (confirmed)
       │       │
       │       ↓
       │   Provider.deleteEmployeeViaApi(employeeId)
       │       │
       │       ↓
       │   EmployeeService.deleteEmployee(employeeId)
       │       │
       │       ↓
       │   ApiService.delete('/employees/delete/{id}')
       │       │
       │       ↓
       │   Backend processes:
       │     - Validates permissions
       │     - Deletes employee
       │     - May handle cascading deletes
       │       │
       │       ↓
       │   Response returned
       │       │
       │   ✓ Success (200)
       │   │   │
       │   │   ↓
       │   │   Employee removed from:
       │   │   - _apiEmployees list
       │   │   - _employeeList
       │   │   │
       │   │   ↓
       │   │   Success message shown
       │   │   │
       │   │   ↓
       │   │   Detail dialog closes
       │   │   │
       │   │   ↓
       │   │   List refreshes (employee gone)
       │   │
       │   ✗ Error (4xx/5xx)
       │       │
       │       ↓
       │       Error message shown
       │       │
       │       ↓
       │       Employee not deleted
```

## 🔐 Authentication Flow

```
All API calls include:
       │
       ↓
Headers: {
  'Content-Type': 'application/json',
  'Authorization': 'Bearer {accessToken}'
}
       │
       ↓
Backend validates token
       │
   ✓ Valid → Process request
   │
   ✗ Invalid (401)
       │
       ↓
       User redirected to login
       │
       ↓
       Login successful
       │
       ↓
       New token saved
       │
       ↓
       User returns to previous screen
```

## 🌐 Platform-Aware URL Resolution

```
App starts
    │
    ↓
ApiConstants.baseUrl getter called
    │
    ├─→ Is Web? → 'http://localhost:3000/v1/api'
    │
    ├─→ Is Android? → 'http://10.0.2.2:3000/v1/api'
    │
    └─→ Other (iOS/Desktop) → 'http://localhost:3000/v1/api'
    │
    ↓
Base URL used for all API calls
```

## 📱 State Management Flow

```
UI Component (Widget)
       │
       ↓
Provider.of<EmployeeProvider>(context)
       │
       ├─→ Read state:
       │   - employeeList
       │   - isLoading
       │   - error
       │   - pagination
       │
       └─→ Call methods:
           - fetchEmployeesFromApi()
           - addEmployeeViaApi()
           - updateEmployeeViaApi()
           - deleteEmployeeViaApi()
           │
           ↓
       State changes
           │
           ↓
       notifyListeners() called
           │
           ↓
       All listening widgets rebuild
           │
           ↓
       UI updates with new data
```

## 🎯 Error Handling Flow

```
API call made
    │
    ↓
Try-catch block
    │
    ├─→ Success
    │   │
    │   ↓
    │   Parse response
    │   │
    │   ↓
    │   Update state
    │   │
    │   ↓
    │   UI shows data
    │
    └─→ Error
        │
        ├─→ 401 Unauthorized
        │   └→ Redirect to login
        │
        ├─→ 404 Not Found
        │   └→ Show "Not found" message
        │
        ├─→ 409 Conflict
        │   └→ Show "Duplicate data" message
        │
        ├─→ 422 Validation Error
        │   └→ Show validation errors
        │
        ├─→ 500 Server Error
        │   └→ Show "Server error" message
        │
        └─→ Network Error
            └→ Show "No connection" message
            │
            ↓
        User can:
        - Retry
        - Go back
        - Report issue
```

## 📊 Data Transformation Flow

```
Backend Response (JSON)
       │
       ↓
ApiService._handleResponse()
  - Checks status code
  - Parses JSON
  - Handles errors
       │
       ↓
Service Layer (EmployeeService)
  - Validates structure
  - Creates model from JSON
       │
       ↓
Model Classes
  - EmployeeListResponse
  - EmployeeDetailResponse
  - Employee / ApiEmployee
       │
       ↓
Provider Layer (EmployeeProvider)
  - Updates state lists
  - Manages loading/error states
       │
       ↓
UI Layer (Widgets)
  - Displays data
  - Handles user interactions
```

## 🔄 Refresh Flow

```
Pull-to-Refresh
       │
       ↓
RefreshIndicator shows
       │
       ↓
fetchEmployeesFromApi() called
       │
       ↓
API request made
       │
       ↓
New data received
       │
       ↓
_employeeList updated
       │
       ↓
notifyListeners() called
       │
       ↓
UI rebuilds with new data
       │
       ↓
RefreshIndicator hides
```

---

These diagrams show the complete flow of data through the application for all CRUD operations. Each operation follows a similar pattern:

1. **UI Interaction** → User action
2. **Provider** → State management
3. **Service** → Business logic
4. **ApiService** → HTTP calls
5. **Backend** → Data processing
6. **Response** → Data transformation
7. **UI Update** → Display results
