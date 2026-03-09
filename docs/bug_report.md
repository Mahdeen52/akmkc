# Bug Report & Resolution Log: YouNeed Platform

This report identifies the critical bugs encountered during development and the steps taken to resolve them.

## 🔴 Resolved Bugs

### 1. "No Overlay widget found" Runtime Crash
- **Symptom**: The app crashed with an error when a background timer tried to show a `TopNotification` alert.
- **Root Cause**: The context used for `Overlay.of(context)` was invalid because it was being called from a background `onAlert` listener that didn't have a stable UI context.
- **Resolution**: Implemented a `GlobalKey<NavigatorState>` in `main.dart` and updated the listener to use `navigatorKey.currentState!.overlay!.context`.

### 2. Missing `ValueNotifier` Type in Production
- **Symptom**: Compilation failed with "Type 'ValueNotifier' not found."
- **Root Cause**: Accidental removal of `package:flutter/foundation.dart` during a code merge.
- **Resolution**: Restored the missing import in `notification_service.dart`.

### 3. Persistent Reminders after Payment
- **Symptom**: 15-second payment alerts continued firing even after the user had already paid via the QR scanner.
- **Root Cause**: The `NotificationService` timer didn't check the order status from `OrderService` before firing.
- **Resolution**: Added a status check inside the `Timer.periodic` loop. If `order.status != 'due'`, the reminders stop automatically.

### 4. Broken Layout on Web (TopNotification)
- **Symptom**: Success/Error toasts were not rendering correctly or were missing labels in Chrome.
- **Root Cause**: Lack of `Directionality` and `Material` wrappers inside the Overlay entry.
- **Resolution**: Wrapped the `TopNotification` widget with `Directionality` and `Material` to ensure consistent rendering across Web and Mobile.

## 🟡 Known Limitations

### 1. Mock Payment Gateway
- **Issue**: The actual transfer of funds is simulated.
- **Status**: Intended behavior for this version. Future versions will integrate with SSLCommerz or Stripe.

### 2. Localhost vs 127.0.0.1
- **Issue**: Some browser environments failed to connect to `localhost`.
- **Status**: Resolved by standardizing on `127.0.0.1` in `ApiConfig`.

---
*Maintained by the YouNeed Quality Assurance team.*
