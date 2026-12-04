# Instala Windscribe (Android) dentro del emulador y lo deja listo para loguearse.
# La VPN corre dentro de Android: solo afecta al emulador, no al PC.
$ErrorActionPreference = "Continue"
$sdk  = Join-Path $env:LOCALAPPDATA "Android\Sdk"
$adb  = Join-Path $sdk "platform-tools\adb.exe"
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$apk  = Join-Path $root "tools\windscribe.apk"

if (-not (Test-Path $apk)) {
    Write-Host "Descargando Windscribe Android..."
    $url = "https://github.com/Windscribe/Android-App/releases/download/v4.4/mobile-v4.4.apk"
    & curl.exe -L --retry 3 -sS -o $apk $url
    if ($LASTEXITCODE -ne 0) { throw "No se pudo descargar la VPN." }
}

& $adb -s emulator-5554 start-server | Out-Null
$state = (& $adb -s emulator-5554 get-state 2>$null)
if ($state -ne "device") { throw "El emulador no esta corriendo. Abri Xuper Crystal PC primero." }

& $adb -s emulator-5554 install -r -g $apk | Out-Host
& $adb -s emulator-5554 shell "monkey -p com.windscribe.vpn -c android.intent.category.LAUNCHER 1" | Out-Null

Write-Host ""
Write-Host "Windscribe abierto en el emulador."
Write-Host "1) Inicia sesion con tu cuenta."
Write-Host "2) Elegi Canada y conecta."
Write-Host "3) Volve a abrir Xuper Crystal PC."
