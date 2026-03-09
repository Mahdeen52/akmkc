# Implementation Plan: Fix Login and Register with OTP Support

Align the backend authentication service with the mobile app's requirements for Phone, OTP, and PIN-based registration and login.

## Proposed Changes

### Backend: `auth` service

#### [MODIFY] [user.go](file:///d:/coady2/services/auth/internal/models/user.go)
- Add `Phone` field to the `User` struct.
- Make `Email` optional if `Phone` is present.

#### [MODIFY] [user_repository.go](file:///d:/coady2/services/auth/internal/repository/user_repository.go)
- Add `GetUserByPhone` method to retrieve users by phone number.
- Update `EnsureIndices` to include a unique index on the `phone` field.

#### [MODIFY] [auth_handler.go](file:///d:/coady2/services/auth/internal/handlers/auth_handler.go)
- Update `RegisterRequest` to include `Phone`.
- Update `LoginRequest` to include `Phone`.
- Update `Register` logic:
    - Check if phone already exists.
    - (Optional) Check `otps` collection in MongoDB to verify that the phone was recently verified.
- Update `Login` logic:
    - Attempt to find the user by `Phone`.

### Backend: `otp` service
- No changes needed (already supports phone-based OTP).

### Frontend: `mobile_app`

#### [MODIFY] [auth_service.dart](file:///d:/coady2/mobile_app/lib/services/auth_service.dart)
- Remove mock implementations for `register`, `login`, `sendOtp`, and `verifyOtp`.
- Implement these methods using the `http` package to call the endpoints defined in `ApiConfig`.
- Correctly handle token storage using `SharedPreferences`.

## Verification Plan

### Automated Tests
- I will create a Go test script in `services/auth/test_auth_flow.go` to:
    1. Call `otp/send` for a test phone number.
    2. Read the generated OTP from the MongoDB `otps` collection (or `otp_code.txt` if using console provider).
    3. Call `otp/verify` with the code.
    4. Call `auth/register` with the verified phone.
    5. Call `auth/login` to get a token.
    6. Verify the token by calling `profile`.

### Manual Verification
- Run the Flutter app and go through the registration flow:
    1. Enter phone number.
    2. Check console for OTP (since `OTP_PROVIDER=console`).
    3. Enter OTP in the app.
    4. Set PIN and register.
    5. Verify successful login and navigation.
