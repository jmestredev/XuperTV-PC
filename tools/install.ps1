# ============================================================
#  Xuper Crystal PC - instalador del entorno Android
#  Descarga motor + imagen del sistema y crea el dispositivo.
#  NO necesita permisos de administrador ni Java.
# ============================================================
$ErrorActionPreference = "Stop"
$ProgressPreference    = "SilentlyContinue"

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$sdk  = Join-Path $env:LOCALAPPDATA "Android\Sdk"
$dl   = Join-Path $sdk ".downloads"
New-Item -ItemType Directory -Force -Path $dl | Out-Null

function Get-Pkg($url, $file) {
    $out = Join-Path $dl $file
    if ((Test-Path $out) -and ((Get-Item $out).Length -gt 1MB)) {
        Write-Host "  ya descargado: $file"
        return $out
    }
    Write-Host "  descargando $file ..."
    $tmp = "$out.part"
    if (Test-Path $tmp) { Remove-Item $tmp -Force }
    # curl escribe en disco progresivamente (Invoke-WebRequest bufferiza)
    & curl.exe -L --retry 5 --retry-delay 3 --connect-timeout 30 -sS -o $tmp $url
    if ($LASTEXITCODE -ne 0) { throw "Fallo la descarga de $url" }
    Move-Item $tmp $out -Force
    return $out
}

function Expand-To($zip, $dest) {
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $z = [System.IO.Compression.ZipFile]::OpenRead($zip)
    try {
        foreach ($e in $z.Entries) {
            if ($e.FullName.EndsWith("/")) { continue }
            $rel  = $e.FullName
            $target = Join-Path $dest $rel
            New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
            [System.IO.Compression.ZipFileExtensions]::ExtractToFile($e, $target, $true)
        }
    } finally { $z.Dispose() }
}

$base = "https://dl.google.com/android/repository"

Write-Host "[1/4] Herramientas de depuracion (adb)..."
$pt = Get-Pkg "$base/platform-tools-latest-windows.zip" "platform-tools.zip"
Expand-To $pt $sdk

Write-Host "[2/4] Motor del emulador (435 MB)..."
$em = Get-Pkg "$base/emulator-windows_x64-16970787.zip" "emulator.zip"
Expand-To $em $sdk

Write-Host "[3/4] Imagen Android 11 x86_64 con traduccion ARM (1,4 GB)..."
$si = Get-Pkg "$base/sys-img/google_apis/x86_64-30_r16.zip" "sysimg.zip"
$siDir = Join-Path $sdk "system-images\android-30\google_apis\x86_64"
Expand-To $si $siDir
# Algunos paquetes traen una carpeta x86_64/ dentro
if (-not (Test-Path (Join-Path $siDir "system.img"))) {
    $inner = Join-Path $siDir "x86_64"
    if (Test-Path (Join-Path $inner "system.img")) {
        Get-ChildItem $inner -Force | Move-Item -Destination $siDir -Force
        Remove-Item $inner -Recurse -Force
    }
}
if (-not (Test-Path (Join-Path $siDir "system.img"))) { throw "La imagen del sistema no quedo bien extraida." }

Write-Host "[4/4] Creando dispositivo virtual XuperCrystal..."
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root "tools\create_avd.ps1")
if ($LASTEXITCODE -ne 0) { throw "No se pudo crear el AVD." }

Write-Host ""
Write-Host "Listo. Abriendo Xuper Crystal PC..."
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root "XuperCrystal.ps1")
