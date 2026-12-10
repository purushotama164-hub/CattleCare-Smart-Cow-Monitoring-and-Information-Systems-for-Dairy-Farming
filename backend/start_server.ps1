$ErrorActionPreference = "Stop"
$BackendDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $BackendDir

Write-Host "=== CattleCare FastAPI Server Launcher ===" -ForegroundColor Green

# 1. Check PostgreSQL connection
Write-Host "[1/4] Checking PostgreSQL database..."
& "$BackendDir\venv\Scripts\python.exe" -c "from app.database import engine; from sqlalchemy import text; conn = engine.connect(); conn.execute(text('SELECT 1')); print('PostgreSQL OK')"

# 2. Clear any stale process holding port 8000
$existing = Get-NetTCPConnection -LocalPort 8000 -State Listen -ErrorAction SilentlyContinue
if ($existing) {
    foreach ($conn in $existing) {
        Write-Host "[2/4] Stopping old process on port 8000 (PID $($conn.OwningProcess))..."
        Stop-Process -Id $conn.OwningProcess -Force -ErrorAction SilentlyContinue
    }
    Start-Sleep -Seconds 1
}

# 3. Check Windows Firewall rule for TCP port 8000
$fwRule = Get-NetFirewallRule -DisplayName "CattleCare Backend Port 8000" -ErrorAction SilentlyContinue
if (-not $fwRule) {
    Write-Host "[!] Warning: Windows Firewall rule 'CattleCare Backend Port 8000' not found!" -ForegroundColor Red
    Write-Host "    Wireless mobile phones may be blocked until you run 'allow_firewall_port_8000.bat' once as Administrator." -ForegroundColor Yellow
}

# 4. Setup ADB reverse if an Android phone/emulator is connected over USB
$adb = "$env:LOCALAPPDATA\Android\sdk\platform-tools\adb.exe"
if (Test-Path $adb) {
    $devices = & $adb devices | Select-String "\tdevice$"
    if ($devices) {
        Write-Host "[3/4] Setting up USB adb reverse (tcp:8000 -> tcp:8000)..."
        & $adb reverse tcp:8000 tcp:8000 | Out-Null
    }
}

# 5. Print reachable LAN URLs for mobile testing
Write-Host "`n[4/4] Reachable CattleCare API URLs (Port 8000):" -ForegroundColor Cyan
$ips = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object {
    $_.IPAddress -ne "127.0.0.1" -and $_.InterfaceAlias -notmatch "VirtualBox|vEthernet|Loopback"
}).IPAddress
foreach ($ip in $ips) {
    Write-Host "  -> Mobile Phone (Same Wi-Fi/Hotspot): http://${ip}:8000/api/v1" -ForegroundColor Yellow
}
Write-Host "  -> USB Phone (adb reverse) / PC:      http://127.0.0.1:8000/api/v1" -ForegroundColor Yellow
Write-Host "  -> Android Emulator:                  http://10.0.2.2:8000/api/v1`n" -ForegroundColor Yellow

# 5. Start uvicorn bound to 0.0.0.0:8000
& "$BackendDir\venv\Scripts\python.exe" -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --timeout-keep-alive 30
