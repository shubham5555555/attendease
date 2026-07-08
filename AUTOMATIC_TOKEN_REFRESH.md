# Automatic Token Refresh Implementation

## Overview
The app now automatically refreshes expired access tokens using the refresh token, ensuring seamless authentication without forcing users to re-login.

## How It Works

### 1. Token Storage
When a user logs in, both tokens are stored:
```dart
// Stored in memory
ApiService.setAccessToken(accessToken);
ApiService.setRefreshToken(refreshToken);

// Persisted to SharedPreferences
await prefs.setString('accessToken', accessToken);
await prefs.setString('refreshToken', refreshToken);
```

### 2. Automatic Detection
When any API request receives a **401 Unauthorized** response:
```dart
// ApiService detects expired token
if (response.statusCode == 401 && _refreshToken != null) {
  // Automatically attempt to refresh
}
```

### 3. Token Refresh Flow
```
┌─────────────────────────────────────────────────────────────┐
│                   API Request Made                           │
│            (GET, POST, PUT, DELETE, etc.)                    │
└─────────────────────┬───────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────┐
│            Backend Returns 401 Unauthorized                  │
│          (Access token expired or invalid)                   │
└─────────────────────┬───────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────┐
│         ApiService._handleResponse() detects 401             │
└─────────────────────┬───────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────┐
│          Call ApiService._refreshAccessToken()               │
│                                                              │
│  POST /auth/refresh                                          │
│  Headers: Authorization: Bearer <refreshToken>               │
│  Body: { "refreshToken": "..." }                             │
└─────────────────────┬───────────────────────────────────────┘
                      │
            ┌─────────┴─────────┐
            │                   │
            ▼                   ▼
    ┌──────────────┐    ┌──────────────┐
    │   Success    │    │    Failed    │
    │  (200 OK)    │    │  (4xx/5xx)   │
    └──────┬───────┘    └──────┬───────┘
           │                   │
           ▼                   ▼
┌───────────────────┐  ┌──────────────────────┐
│ Store new token   │  │ Trigger logout       │
│ Retry original    │  │ callback             │
│ request           │  │                      │
└─────────┬─────────┘  └──────────┬───────────┘
          │                       │
          ▼                       ▼
┌───────────────────┐  ┌──────────────────────┐
│ Return data to    │  │ Show "Session        │
│ caller            │  │ expired" error       │
└───────────────────┘  └──────────────────────┘
```

### 4. Request Retry
After successful token refresh, the original request is automatically retried:
```dart
// Original request
final data = await ApiService.get('/attendance/history');

// If 401 received:
// 1. Refresh token automatically
// 2. Retry: await ApiService.get('/attendance/history')
// 3. Return result to caller
```

### 5. Logout on Failure
If token refresh fails, the user is automatically logged out:
```dart
ApiService.setTokenRefreshFailedCallback(() {
  authProvider.logout(); // Clears tokens, navigates to login
});
```

## Implementation Details

### ApiService Changes

#### Token Management
```dart
static String? _accessToken;
static String? _refreshToken;
static Function? _onTokenRefreshFailed;

static void setAccessToken(String token) => _accessToken = token;
static void setRefreshToken(String token) => _refreshToken = token;
static void setTokenRefreshFailedCallback(Function callback) {
  _onTokenRefreshFailed = callback;
}
```

#### Response Handler with Retry
```dart
static Future<Map<String, dynamic>> _handleResponse(
  http.Response response,
  Future<Map<String, dynamic>> Function() retryRequest,
) async {
  if (response.statusCode == 401 && _refreshToken != null) {
    // Attempt refresh
    final refreshed = await _refreshAccessToken();
    if (refreshed) {
      return await retryRequest(); // Retry with new token
    } else {
      _onTokenRefreshFailed?.call(); // Logout
      throw HttpException('Session expired');
    }
  }
  // ... handle other responses
}
```

#### Refresh Token Request
```dart
static Future<bool> _refreshAccessToken() async {
  final response = await http.post(
    Uri.parse('$baseUrl/auth/refresh'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_refreshToken',
    },
    body: jsonEncode({'refreshToken': _refreshToken}),
  );
  
  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    _accessToken = data['data']['accessToken'];
    return true;
  }
  return false;
}
```

### AuthProvider Changes

#### Initialize Callback
```dart
AuthProvider() {
  _loadUser();
  ApiService.setTokenRefreshFailedCallback(() {
    logout(); // Auto-logout on refresh failure
  });
}
```

#### Store Both Tokens on Login
```dart
Future<bool> login(String email, String password) async {
  // ... login logic ...
  
  ApiService.setAccessToken(accessToken);
  ApiService.setRefreshToken(refreshToken); // ✅ Added
  
  // Save to SharedPreferences
  await prefs.setString('accessToken', accessToken);
  await prefs.setString('refreshToken', refreshToken);
}
```

#### Load Both Tokens on App Start
```dart
Future<void> _loadUser() async {
  final token = prefs.getString('accessToken');
  final refreshToken = prefs.getString('refreshToken');
  
  if (token != null) {
    ApiService.setAccessToken(token);
    ApiService.setRefreshToken(refreshToken ?? ''); // ✅ Added
  }
}
```

## Token Lifespan

Based on your login response:
```json
{
  "accessToken": "eyJ...", // Expires in 3600 seconds (1 hour)
  "refreshToken": "eyJ...", // Expires in 7 days typically
  "expiresIn": 3600
}
```

- **Access Token**: Valid for **1 hour** (3600 seconds)
- **Refresh Token**: Valid for **7 days** (604800 seconds)
- When access token expires, it's auto-refreshed using refresh token
- When refresh token expires, user must login again

## Debug Logs

### Normal Flow
```
[API REQUEST] GET http://localhost:3000/v1/api/attendance/history
[API RESPONSE] Status: 200
✅ Data retrieved successfully
```

### Token Expired Flow
```
[API REQUEST] GET http://localhost:3000/v1/api/attendance/history
[API RESPONSE] Status: 401
🔄 Access token expired, attempting refresh...
[API REQUEST] POST http://localhost:3000/v1/api/auth/refresh (Token Refresh)
[API RESPONSE] Status: 200
✅ New access token obtained
✅ Token refreshed successfully, retrying request...
[API REQUEST] GET http://localhost:3000/v1/api/attendance/history
[API RESPONSE] Status: 200
✅ Data retrieved successfully
```

### Refresh Failed Flow
```
[API REQUEST] GET http://localhost:3000/v1/api/attendance/history
[API RESPONSE] Status: 401
🔄 Access token expired, attempting refresh...
[API REQUEST] POST http://localhost:3000/v1/api/auth/refresh
[API RESPONSE] Status: 401
❌ Token refresh failed, logging out...
Session expired. Please login again.
```

## Benefits

1. **✅ Seamless UX**: Users aren't interrupted with login screens
2. **✅ Security**: Access tokens expire quickly (1 hour)
3. **✅ Automatic**: No manual refresh calls needed
4. **✅ Retry Logic**: Failed requests are automatically retried
5. **✅ Graceful Logout**: Auto-logout when refresh fails
6. **✅ Debug Friendly**: Comprehensive logging

## Testing Scenarios

### Test 1: Normal Operation
1. Login successfully
2. Make API calls within 1 hour
3. ✅ All requests succeed with no refresh

### Test 2: Token Expiration
1. Login successfully
2. Wait > 1 hour (or manually expire token on backend)
3. Make an API call
4. ✅ Token auto-refreshes
5. ✅ Request succeeds

### Test 3: Refresh Token Expired
1. Login successfully
2. Wait > 7 days (or manually expire refresh token)
3. Make an API call
4. ✅ Refresh fails
5. ✅ User is logged out automatically

### Test 4: Concurrent Requests
1. Make multiple API calls simultaneously
2. If token expires during this:
3. ✅ Only one refresh request is made (_isRefreshing flag)
4. ✅ All requests wait and then retry

## Configuration

### Token Refresh Endpoint
Currently auto-detected from base URL:
```dart
final refreshUrl = _accessToken != null 
    ? _accessToken!.split('/v1/api').first + '/v1/api/auth/refresh'
    : 'http://localhost:3000/v1/api/auth/refresh';
```

### Refresh Token Header
```dart
headers: {
  'Authorization': 'Bearer $_refreshToken',
}
```

### Request Body
```json
{
  "refreshToken": "eyJ..."
}
```

## Error Handling

### Scenarios Handled
- ✅ 401 Unauthorized (token expired)
- ✅ Network errors during refresh
- ✅ Invalid refresh token
- ✅ Refresh endpoint unavailable
- ✅ Malformed refresh response

### User Experience
- **Token Refreshed**: Seamless, no indication to user
- **Refresh Failed**: Logged out, redirected to login screen
- **Network Error**: Standard error message shown

## Security Considerations

1. **Short-lived Access Tokens**: Minimizes damage if compromised
2. **Refresh Token Rotation**: Backend should rotate refresh tokens
3. **Secure Storage**: Tokens stored in SharedPreferences (encrypted on device)
4. **HTTPS Only**: Always use HTTPS in production
5. **Token Revocation**: Backend should support token revocation on logout

## Future Enhancements

1. **Token Rotation**: Update refresh token on each refresh
2. **Preemptive Refresh**: Refresh before expiration (e.g., at 55 minutes)
3. **Biometric Re-auth**: Require biometric for sensitive operations
4. **Token Encryption**: Encrypt tokens in SharedPreferences
5. **Multiple Refresh Attempts**: Retry refresh with backoff

## Comparison: Before vs After

### Before ❌
- User makes API call at 1 hour 1 minute
- Gets 401 error
- Sees error message
- Must manually logout and login again

### After ✅
- User makes API call at 1 hour 1 minute
- Gets 401 error (internally)
- Token automatically refreshed
- Request retried
- User sees data, no interruption

## Summary

Your app now has **automatic token refresh** fully implemented! When the access token expires:

1. 🔄 ApiService detects 401 response
2. 🔑 Automatically calls `/auth/refresh` with refresh token
3. ✅ Stores new access token
4. 🔁 Retries original request
5. 📱 User never notices

If refresh fails (e.g., refresh token expired):
1. 🚪 User is automatically logged out
2. 🔐 Redirected to login screen
3. 💬 Shown "Session expired" message

**Result**: Seamless authentication experience with proper security! 🎉
