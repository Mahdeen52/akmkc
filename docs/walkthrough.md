# Project Summary: YouNeed BNPL Platform

The "YouNeed" platform aims to provide a premium, secure, and user-centric Buy Now Pay Later (BNPL) dashboard. It integrates a Flutter mobile application with a Go-based microservices architecture to manage credit, payments, and notifications.

## 🛡️ Core Pillars & Architecture

### 1. Secure Authentication (Phone + OTP + PIN)
We shifted from simulated email/password login to a real, mobile-first authentication flow.
- **Backend (`auth` service)**: Uses phone numbers as unique identifiers and hashed PINs (via `bcrypt`) for security.
- **OTP Logic (`otp` service)**: Generates 6-digit codes and verifies them before allowing registration or sensitive actions.
- **Frontend (`AuthService`)**: Performs real HTTP calls to backend services, handling JWT tokens for permanent session management.

### 2. Intelligent Notification Engine
The system no longer uses mock data; every notification represents a real user event or system requirement.
- **System Events**: Automated notifications for Welcome, Login success, Order placement, and Payment confirmation.
- **Robust UI (`TopNotification`)**: A custom-built toast system that uses `OverlayEntry` to float above all screens, ensuring notifications are never missed, even on web.
- **Periodic Reminders**: To ensure financial responsibility, the app triggers a **15-second interval alert** for any due payments.
- **State-Aware Logic**: Reminders are "smart"—they stop automatically as soon as an order status is marked as 'paid' in the shared `OrderService`.

### 3. BNPL Storefront & Credit System
A high-end shopping experience where credit is dynamic and earned.
- **Personalized Plans**: Users can choose from Silver, Gold, or Platinum plans in `BnplPlansScreen`, each with different interest rates and durations based on their credit reputation.
- **Unified Order Tracking**: Both immediate "Pay Now" and BNPL "Pay Later" orders are tracked in `OrderService`, feeding into a real-time **Due Payment Dashboard**.
- **QR Payment Integration**: The scan-to-pay feature facilitates quick settlement of dues, instantly updating the credit score and stopping payment reminders.

### 4. Developer Infrastructure
We've automated the local development environment for rapid testing.
- **[run_services_local.ps1](file:///d:/coady2/run_services_local.ps1)**: Starts all Go microservices with a single command, setting up environment variables and DB connections.
- **[verify_auth.ps1](file:///d:/coady2/services/verify_auth.ps1)**: A full-flow testing script that validates the entire API chain from OTP request to JWT-protected profile retrieval.

## 🚀 Aim of the Implementation
The goal is to transition from a mockup to a **production-ready BNPL solution**. By replacing simulated logic with real state management and API interactions, the platform now provides a reliable, secure environment for users to manage their credit and purchases.
