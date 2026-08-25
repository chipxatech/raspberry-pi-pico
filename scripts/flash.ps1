# ==============================================================================
# Script: flash.ps1
# Company: CONG TY TNHH CONG NGHE CHIPXA (MST: 0111399950)
# Address: Dong Lu - Hung Dao - Ha Noi - Viet Nam
# Author: Hoang Tien Son (Phone: 0971399950)
# Description: Automated Pico UF2 Flasher with dynamic RPI-RP2 drive detection
# ==============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$ProjectRoot = Resolve-Path "$PSScriptRoot\.."
$BuildDir = Join-Path $ProjectRoot "build"
$TargetName = "Raspberry-Pi-Pico-Blink"
$Uf2File = Join-Path $BuildDir "$TargetName.uf2"

Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host "   CONG TY TNHH CONG NGHE CHIPXA - CHIPXA CO., LTD     " -ForegroundColor Cyan
Write-Host "   MST: 0111399950 | Hotline: 0971399950               " -ForegroundColor Cyan
Write-Host "   Dia chi: Dong Lu - Hung Dao - Ha Noi - Viet Nam     " -ForegroundColor Cyan
Write-Host "   Tac gia: Hoang Tien Son                             " -ForegroundColor Cyan
Write-Host "   Raspberry Pi Pico RP2040 - UF2 Auto Flasher        " -ForegroundColor Cyan
Write-Host "=======================================================" -ForegroundColor Cyan

# 1. Check if firmware .uf2 exists
if (-not (Test-Path $Uf2File)) {
    Write-Host "[ERROR] UF2 firmware not found at: $Uf2File" -ForegroundColor Red
    Write-Host "[INFO] Please run .\scripts\build.ps1 first to compile the project." -ForegroundColor Yellow
    exit 1
}

Write-Host "[INFO] UF2 Firmware Path: $Uf2File" -ForegroundColor Gray

# 2. Dynamic detection of RPI-RP2 volume across all drives
function Find-PicoDrive {
    # Method 1: Get-Volume (Standard modern PowerShell)
    try {
        $vols = Get-Volume -ErrorAction SilentlyContinue | Where-Object { 
            ($_.FriendlyName -eq "RPI-RP2" -or $_.FileSystemLabel -eq "RPI-RP2") -and $_.DriveLetter 
        }
        if ($vols) {
            $drive = ($vols | Select-Object -First 1).DriveLetter + ":"
            return $drive
        }
    } catch {}

    # Method 2: Get-CimInstance Win32_Volume (WMI Fallback)
    try {
        $wmiVols = Get-CimInstance Win32_Volume -ErrorAction SilentlyContinue | Where-Object { 
            ($_.Label -eq "RPI-RP2" -or $_.Name -like "*RPI-RP2*") -and $_.DriveLetter 
        }
        if ($wmiVols) {
            return ($wmiVols | Select-Object -First 1).DriveLetter
        }
    } catch {}

    # Method 3: Scan all drive letters for INFO_UF2.TXT signature
    $drives = [System.IO.DriveInfo]::GetDrives() | Where-Object { $_.IsReady -and $_.DriveType -eq 'Removable' }
    foreach ($d in $drives) {
        if ($d.VolumeLabel -eq "RPI-RP2" -or (Test-Path (Join-Path $d.RootDirectory.FullName "INFO_UF2.TXT"))) {
            return $d.RootDirectory.FullName.TrimEnd('\')
        }
    }

    return $null
}

$picoDrive = Find-PicoDrive

if ($picoDrive) {
    Write-Host "`n=======================================================" -ForegroundColor Green
    Write-Host " [STATUS] : PICO DETECTED" -ForegroundColor Green
    Write-Host " [DRIVE]  : $picoDrive\" -ForegroundColor Green
    Write-Host "=======================================================" -ForegroundColor Green

    # Safety check: ensure we are writing to RPI-RP2
    $targetPath = Join-Path "$picoDrive\" "$TargetName.uf2"
    Write-Host "`n[FLASH] Copying firmware to $targetPath ..." -ForegroundColor Yellow

    try {
        Copy-Item -Path $Uf2File -Destination "$picoDrive\" -Force
        
        # Wait a moment for RP2040 bootloader to consume UF2 and auto-reset
        Start-Sleep -Milliseconds 1200
        
        Write-Host "=======================================================" -ForegroundColor Green
        Write-Host " [STATUS]       : FLASH SUCCESS" -ForegroundColor Green
        Write-Host " [MESSAGE]      : Firmware transferred! RP2040 is rebooting." -ForegroundColor Green
        Write-Host " [LED ACTIVITY] : Builtin LED (GPIO 25) is blinking every 500 ms." -ForegroundColor Green
        Write-Host "=======================================================" -ForegroundColor Green
        exit 0
    } catch {
        Write-Host "=======================================================" -ForegroundColor Red
        Write-Host " [STATUS] : FLASH FAILED" -ForegroundColor Red
        Write-Host " [ERROR]  : $_" -ForegroundColor Red
        Write-Host "=======================================================" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "`n=======================================================" -ForegroundColor Yellow
    Write-Host " [STATUS] : PICO NOT DETECTED (BOOTSEL mode not active)" -ForegroundColor Yellow
    Write-Host "=======================================================" -ForegroundColor Yellow
    Write-Host "`nHUONG DAN DUA RASPBERRY PI PICO VAO CHE DO BOOTSEL:" -ForegroundColor Cyan
    Write-Host " 1. Rut cap USB Type-C khoi Raspberry Pi Pico." -ForegroundColor White
    Write-Host " 2. Nhan va GIU nut 'BOOTSEL' tren board Pico." -ForegroundColor White
    Write-Host " 3. Cam lai cap USB Type-C vao may tinh (van giu nut BOOTSEL)." -ForegroundColor White
    Write-Host " 4. Sau 2 giay, THA nut BOOTSEL ra." -ForegroundColor White
    Write-Host " 5. Windows se nhan o dia co ten 'RPI-RP2' (vi du D:, E:, F:...)." -ForegroundColor White
    Write-Host "`nSau do, chay lai lenh sau de nap:" -ForegroundColor Yellow
    Write-Host "   powershell -ExecutionPolicy Bypass -File .\scripts\flash.ps1`n" -ForegroundColor Green
    exit 0
}
