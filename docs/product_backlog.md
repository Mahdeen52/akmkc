# Product Backlog: YouNeed BNPL Platform

This backlog tracks the features, user stories, and technical requirements for the YouNeed ecosystem.

## 🟢 Completed Features

### 🔐 Authentication & Identity
- **Phone-Based Auth**: Users can register and login using phone numbers instead of emails.
- **OTP Verification**: Real 2FA flow via `otp-service` to secure account creation.
- **PIN Support**: Lightweight 4-6 digit PIN entry for mobile-first accessibility.
- **JWT Tokens**: Secure stateless authentication across microservices.

### 🛍️ Shopping & BNPL Flow
- **Curated Storefront**: Browsing categories and high-quality product listings.
- **Dynamic Cart**: Real-time total calculation and eligibility warnings.
- **Tiered BNPL Plans**: Choice of Silver, Gold, or Platinum plans with differing terms.
- **Due Payment Dashboard**: Unified view of all outstanding and completed payments.

### 🔔 Notification Engine
- **Global Toast System**: Top-aligned, high-priority notifications that work across all screens.
- **Persistent Inbox**: History of system events (orders, logins, registration).
- **Periodic Payment Reminders**: Automated 15-second logic to prompt users for due payments.
- **Smart Shutdown**: Automatic cancellation of reminders as soon as an order is 'paid'.

### 💳 Payments
- **QR Payment Scanner**: Real-time scan-to-pay functionality for quick debt settlement.
- **Manual Payment**: Interface to pay single or bulk dues via the dashboard.

## 🟡 In Progress / Planned

### 📈 Analytics & Credit Scoring
- **AI-Driven Credit Scoring**: Predicting default risk based on granular shopping patterns.
- **Credit Limit Increase Requests**: UI for users to request higher tiers manually.

### 🌍 Localization & Scale
- **Multi-Language Support**: RTL and local dialect support.
- **Merchant Portal**: A separate dashboard for vendors to manage their inventory and sales.

---
*Created as part of the project final delivery.*
