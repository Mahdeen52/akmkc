# YouNeed: Premium BNPL Ecosystem

[![GitHub](https://img.shields.io/badge/GitHub-Repository-blue?logo=github)](https://github.com/Mahdeen52/akmk)

YouNeed is a sophisticated Buy Now Pay Later (BNPL) platform that empowers users with reputation-based credit access for essential goods. This repository contains the complete ecosystem, including Go microservices and a Flutter mobile application.

## 🔗 Project Links
- **Source Code**: [https://github.com/Mahdeen52/akmk](https://github.com/Mahdeen52/akmk)
- **Bug Report**: [View Bug Report](docs/bug_report.md)
- **Product Backlog**: [View Backlog](docs/product_backlog.md)

---

## 🚀 Step-by-Step Setup Guide

### 1. Prerequisites
- **Docker & Docker Compose**: For containerized microservices.
- **Go 1.21+**: For local backend development.
- **Flutter SDK**: For the mobile application.
- **MongoDB**: The primary data store.

### 2. Running the Backend (Microservices)
You can run the backend using our automated script or manually via Docker.

#### Option A: Automated (Windows/PowerShell)
```powershell
./run_services_local.ps1
```

#### Option B: Docker Compose
```bash
cd services
docker-compose up --build -d
```

#### Verification
Once running, check the health endpoints:
- **Auth Service**: `http://localhost:8080/health`
- **Credit Service**: `http://localhost:8081/health`
- **Payment Service**: `http://localhost:8082/health`
- **KYC Service**: `http://localhost:8083/health`

### 3. Running the Frontend (Flutter App)
1. Navigate to the mobile app directory:
   ```bash
   cd mobile_app
   ```
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application (Chrome or Mobile):
   ```bash
   flutter run -d chrome
   ```

---

## 🏗️ Architecture Overview
- **Backend**: Go (Gin Gonic) microservices handling Auth, Credit, OTP, and KYC.
- **Frontend**: Flutter with Provider for state management and ValueNotifier for reactive notifications.
- **Database**: MongoDB for distributed data storage.

## 📜 Documentation
Full project details, including design choices and test cases, are available in the [Project Report](docs/project_report.md).
