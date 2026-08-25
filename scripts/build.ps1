# ==============================================================================
# Script: build.ps1
# Company: CONG TY TNHH CONG NGHE CHIPXA (MST: 0111399950)
# Address: Dong Lu - Hung Dao - Ha Noi - Viet Nam
# Author: Hoang Tien Son (Phone: 0971399950)
# Description: Automated CMake & Ninja build for Raspberry Pi Pico RP2040
# ==============================================================================

$ErrorActionPreference = "Stop"
$ProjectRoot = Resolve-Path "$PSScriptRoot\.."
$BuildDir = Join-Path $ProjectRoot "build"
$TargetName = "Raspberry-Pi-Pico-Blink"
$Uf2File = Join-Path $BuildDir "$TargetName.uf2"

Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host "   CONG TY TNHH CONG NGHE CHIPXA - CHIPXA CO., LTD     " -ForegroundColor Cyan
Write-Host "   MST: 0111399950 | Hotline: 0971399950               " -ForegroundColor Cyan
Write-Host "   Dia chi: Dong Lu - Hung Dao - Ha Noi - Viet Nam     " -ForegroundColor Cyan
Write-Host "   Tac gia: Hoang Tien Son                             " -ForegroundColor Cyan
Write-Host "   Raspberry Pi Pico RP2040 - Firmware Build Script    " -ForegroundColor Cyan
Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host " [INFO] Project Directory: $ProjectRoot"
Write-Host " [INFO] Build Directory  : $BuildDir"

# 1. Create build directory if needed
if (-not (Test-Path $BuildDir)) {
    New-Item -ItemType Directory -Path $BuildDir | Out-Null
}

# 2. Configure CMake if build.ninja is not present or clean configuration
try {
    Write-Host "`n[STEP 1/2] Configuring CMake with Ninja generator..." -ForegroundColor Yellow
    Push-Location $BuildDir
    
    # Ensure PICO_SDK_PATH points to local sdk if not set in environment
    if (-not $env:PICO_SDK_PATH) {
        $env:PICO_SDK_PATH = "$ProjectRoot\pico-sdk"
    }

    cmake -G "Ninja" -DCMAKE_BUILD_TYPE=Release ..
    if ($LASTEXITCODE -ne 0) {
        throw "CMake configuration failed with exit code $LASTEXITCODE"
    }

    # 3. Build firmware
    Write-Host "`n[STEP 2/2] Compiling firmware target '$TargetName'..." -ForegroundColor Yellow
    cmake --build . --target $TargetName -j
    if ($LASTEXITCODE -ne 0) {
        throw "Build failed with exit code $LASTEXITCODE"
    }

    Pop-Location

    # 4. Verify UF2 file existence
    if (Test-Path $Uf2File) {
        $fileInfo = Get-Item $Uf2File
        $fileSizeKb = [math]::Round($fileInfo.Length / 1KB, 2)
        Write-Host "`n=======================================================" -ForegroundColor Green
        Write-Host " [STATUS]   : BUILD SUCCESS" -ForegroundColor Green
        Write-Host " [TARGET]   : $TargetName" -ForegroundColor Green
        Write-Host " [SIZE]     : $fileSizeKb KB" -ForegroundColor Green
        Write-Host " [UF2 PATH] : $Uf2File" -ForegroundColor Green
        Write-Host "=======================================================" -ForegroundColor Green
        exit 0
    } else {
        throw "Target UF2 file not found at expected location: $Uf2File"
    }

} catch {
    Pop-Location -ErrorAction SilentlyContinue
    Write-Host "`n=======================================================" -ForegroundColor Red
    Write-Host " [STATUS] : BUILD FAILED" -ForegroundColor Red
    Write-Host " [ERROR]  : $_" -ForegroundColor Red
    Write-Host "=======================================================" -ForegroundColor Red
    exit 1
}
