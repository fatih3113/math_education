param(
    [Parameter(Position=0)]
    [ValidateSet("pair","connect","disconnect","devices","run","help")]
    [string]$Action = "help"
)

# ── Cari ADB ─────────────────────────────────────────────────
$ADB_PATHS = @(
    "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe",
    "$env:USERPROFILE\AppData\Local\Android\Sdk\platform-tools\adb.exe",
    "C:\Android\Sdk\platform-tools\adb.exe"
)
$ADB = $null
foreach ($p in $ADB_PATHS) {
    if (Test-Path $p) { $ADB = $p; break }
}
if (-not $ADB) {
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { $ADB = $cmd.Source }
}
if (-not $ADB) {
    Write-Host "ADB tidak ditemukan! Install Android Studio." -ForegroundColor Red
    exit 1
}

$env:PATH = "$(Split-Path $ADB);$env:PATH"
Write-Host "ADB: $ADB" -ForegroundColor DarkGray

# ── Fungsi ───────────────────────────────────────────────────
function Show-Help {
    Write-Host ""
    Write-Host "Math Buddy - Wireless Debug Helper" -ForegroundColor Cyan
    Write-Host "==================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "LANGKAH SETUP (HP dan PC harus 1 WiFi):" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  1. Aktifkan Developer Mode di HP:" -ForegroundColor Green
    Write-Host "     Pengaturan > Tentang Ponsel > ketuk Nomor Build 7x"
    Write-Host ""
    Write-Host "  2. Aktifkan Wireless Debugging:" -ForegroundColor Green
    Write-Host "     Pengaturan > Opsi Pengembang > Wireless Debugging > ON"
    Write-Host ""
    Write-Host "  3. Pairing pertama kali:" -ForegroundColor Green
    Write-Host "     .\adb_wireless.ps1 pair"
    Write-Host ""
    Write-Host "  4. Connect (tiap sesi):" -ForegroundColor Green
    Write-Host "     .\adb_wireless.ps1 connect"
    Write-Host ""
    Write-Host "  5. Jalankan Flutter ke HP:" -ForegroundColor Green
    Write-Host "     .\adb_wireless.ps1 run"
    Write-Host ""
    Write-Host "Perintah: pair | connect | disconnect | devices | run | help" -ForegroundColor Gray
    Write-Host ""
}

function Do-Pair {
    Write-Host ""
    Write-Host "PAIRING - Android 11+" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Di HP: Wireless Debugging > Hubungkan dengan kode penghubung" -ForegroundColor Yellow
    Write-Host "Catat IP, Port pairing, dan Kode 6 digit yang muncul." -ForegroundColor Yellow
    Write-Host ""
    $ip   = Read-Host "IP HP   (misal: 192.168.1.5)"
    $port = Read-Host "PORT    (misal: 37749)"
    $code = Read-Host "KODE    (misal: 123456)"
    Write-Host ""
    Write-Host "Menghubungkan ke $ip`:$port ..." -ForegroundColor Yellow
    & $ADB pair "$ip`:$port" $code
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "Pairing berhasil! Sekarang jalankan: .\adb_wireless.ps1 connect" -ForegroundColor Green
    }
    else {
        Write-Host ""
        Write-Host "Pairing gagal. Pastikan IP/Port/Kode benar dan WiFi sama." -ForegroundColor Red
    }
}

function Do-Connect {
    Write-Host ""
    Write-Host "CONNECT" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Di HP: Wireless Debugging > lihat IP Address dan Port di atas halaman" -ForegroundColor Yellow
    Write-Host "(Port ini BERBEDA dengan port pairing)" -ForegroundColor Gray
    Write-Host ""
    $ip   = Read-Host "IP HP   (misal: 192.168.1.5)"
    $port = Read-Host "PORT    (misal: 45678)"
    Write-Host ""
    Write-Host "Menghubungkan ke $ip`:$port ..." -ForegroundColor Yellow
    & $ADB connect "$ip`:$port"
    Start-Sleep 1
    $lines = & $ADB devices
    $ok = $lines | Select-String "$ip`:$port\s+device"
    if ($ok) {
        Write-Host ""
        Write-Host "Terhubung! Jalankan: .\adb_wireless.ps1 run" -ForegroundColor Green
    }
    else {
        Write-Host ""
        Write-Host "Gagal. Coba pair ulang atau restart Wireless Debugging di HP." -ForegroundColor Red
    }
}

function Do-Disconnect {
    Write-Host ""
    Write-Host "Memutus semua koneksi..." -ForegroundColor Yellow
    & $ADB disconnect
    Write-Host "Selesai." -ForegroundColor Green
    Write-Host ""
}

function Do-Devices {
    Write-Host ""
    Write-Host "Device ADB:" -ForegroundColor Cyan
    & $ADB devices -l
    Write-Host ""
    Write-Host "Device Flutter:" -ForegroundColor Cyan
    Set-Location "d:\aplikasi_math_education\frontend"
    & flutter devices
    Write-Host ""
}

function Do-Run {
    Write-Host ""
    Write-Host "Menjalankan Math Buddy..." -ForegroundColor Cyan
    Write-Host ""
    $deviceLines = & $ADB devices | Select-String "^\S+\s+device$"
    if ($deviceLines.Count -eq 0) {
        Write-Host "Tidak ada device. Jalankan dulu: .\adb_wireless.ps1 connect" -ForegroundColor Red
        return
    }
    Write-Host "$($deviceLines.Count) device ditemukan." -ForegroundColor Green
    Set-Location "d:\aplikasi_math_education\frontend"
    & flutter run
}

# ── Main ──────────────────────────────────────────────────────
switch ($Action) {
    "pair"       { Do-Pair }
    "connect"    { Do-Connect }
    "disconnect" { Do-Disconnect }
    "devices"    { Do-Devices }
    "run"        { Do-Run }
    default      { Show-Help }
}
