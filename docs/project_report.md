# Project Report: YouNeed BNPL Platform

## 1. Introduction
"YouNeed" is a cutting-edge Buy Now Pay Later (BNPL) solution developed to provide inclusive financial services. The platform is designed to give users immediate access to essential goods while building their credit reputation through a tiered system. By integrating secure authentication, a robust notification engine, and a dynamic storefront, YouNeed addresses the gap between traditional banking and the everyday consumer's needs.

---

## 2. Requirements

### 2.1 Functional Requirements (FR)
- **User Management**: Support for phone-based registration and login with OTP verification and PIN security.
- **Credit Lifecycle**: Dynamic tiering (Silver, Gold, Platinum) and real-time spending limit enforcement.
- **Order Processing**: Ability to select BNPL plans or perform immediate "Pay Now" transactions.
- **Notifications**: System Alerts (Toasts) and persistent notification history.
- **Periodic Reminders**: Automated 15-second intervals to prompt users for due payments.
- **Payment Verification**: QR-code scanning and manual repayment to update order status to 'paid'.

### 2.2 Non-Functional Requirements (NFR)
- **Security**: PIN hashing (bcrypt) and JWT-based session security.
- **Scalability**: Microservices architecture for independent scaling of services.
- **Responsiveness**: Cross-platform support for Mobile and Web (Chrome).
- **Usability**: Minimum interaction paths for common tasks (e.g., repeating a payment).

---

## 3. Design

### 3.1 High-Level Design (HLD)
The system follows a **Microservices Architecture**:
- **Gateway**: Mobile and Web clients interact with dedicated services.
- **Services**: `auth`, `otp`, `credit`, `payment`, and `kyc` act as independent business logic units.
- **Storage**: MongoDB provides a flexible, distributed database layer.

### 3.2 Detailed-Level Design (DLD)
- **Frontend**: Flutter with `Provider` for state management and `ValueListenable` for reactive UI updates (e.g., notification counts).
- **Backend Communication**: RESTful APIs over HTTP/JSON.
- **Notification Logic**: A singleton `NotificationService` managing a `Timer.periodic` loop for state-aware background tasks.

---

## 4. Software & Library Summary
- **Language**: Go (Gin Gonic) and Dart (Flutter).
- **UI Framework**: Vanilla CSS (Web) and Flutter Material Design.
- **State Management**: `provider`, `ValueNotifier`.
- **Backend Packages**: `bcrypt`, `jwt-go`, `mgo` (MongoDB).
- **Automation**: PowerShell (`.ps1`) and Docker Compose.

---

## 5. Project Evaluation & Testing

### 5.1 Test Cases
| ID | Module | Scenario | Expected Result | Result |
|----|--------|----------|-----------------|--------|
| TC1 | Auth | Register with Phone/OTP | Account created, Welcome notification sent. | PASS |
| TC2 | Cart | Exceed Credit Limit | "Caution" toast warns user about ineligibility. | PASS |
| TC3 | Notify | 15s Periodic Reminder | Toast fires every 15 seconds for due orders. | PASS |
| TC4 | Payment| QR Scan Success | Order marked 'paid', reminders stop, credit ↑. | PASS |

### 5.2 Test Execution Results
The system underwent rigorous testing in both mobile and web (Chrome) environments. All core flows—registration, BNPL checkout, and repayment—successfully passed validation.

---

## 6. Analysis: Sustainability & Professional Practices
- **Scalability**: Each service (Auth, Payment) is stateless, allowing for horizontal scaling via Kubernetes.
- **Reusability**: Core UI components (TopNotification, StatCard) are decoupled from business logic and reused across various screens.
- **Energy Efficiency**: Efficient `Timer` management in `NotificationService` ensures minimal battery drain during background tasks.
- **Ethical Standards**: Strict adherence to data privacy (PIN hashing) and financial transparency (detailed payment terms).

---

## 7. Conclusion
YouNeed represents a successful implementation of a complex FinTech ecosystem. By prioritizing user security and financial awareness, the platform fulfills its goal of providing a manageable yet powerful credit solution for modern consumers.

---
*Submitted as Final Project Documentation.*
