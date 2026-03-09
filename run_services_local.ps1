# Run YouNeed Services Locally (No Docker)

# 1. Start Auth Service
Write-Host "Starting Auth Service on port 8080..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd d:\coady2\services\auth; `$env:PORT='8080'; `$env:MONGO_URI='mongodb://localhost:27017'; `$env:DB_NAME='auth_db'; `$env:JWT_SECRET='super-secret-key'; go run cmd/api/main.go"

# 2. Start OTP Service
Write-Host "Starting OTP Service on port 8084..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd d:\coady2\services\otp; `$env:PORT='8084'; `$env:MONGO_URI='mongodb://localhost:27017'; `$env:DB_NAME='youneed_otp'; `$env:OTP_PROVIDER='console'; go run cmd/api/main.go"

Write-Host "`nServices started! Please ensure MongoDB is running at localhost:27017." -ForegroundColor Green
Write-Host "To see the OTP code while registering:" -ForegroundColor Yellow
Write-Host "1. Check the OTP Service console window" -ForegroundColor White
Write-Host "2. OR check d:\coady2\services\otp\otp_code.txt after clicking 'SEND OTP'" -ForegroundColor White
