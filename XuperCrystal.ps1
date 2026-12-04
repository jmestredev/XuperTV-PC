# ============================================================
#  Xuper Crystal Mod - Edicion PC  (lanzador)
#  Arranca Android, aplica el perfil de TV, abre la app a
#  pantalla completa y deja el raton/teclado listos.
#  No requiere permisos de administrador.
# ============================================================
param(
    [switch]$Reinstall,      # reinstala el APK aunque ya exista
    [switch]$Windowed,       # arranca en ventana (sin F11)
    [switch]$KeepConsole     # deja la consola abierta para depurar
)

$ErrorActionPreference = "Continue"
$root   = Split-Path -Parent $MyInvocation.MyCommand.Path

$logDir = Join-Path $root "logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
try { Start-Transcript -Path (Join-Path $logDir "launcher.log") -Append -Force | Out-Null } catch { }

$sdk    = Join-Path $env:LOCALAPPDATA "Android\Sdk"
$adb    = Join-Path $sdk "platform-tools\adb.exe"
$emu    = Join-Path $sdk "emulator\emulator.exe"
$avd    = "XuperCrystal"
$serial = "emulator-5554"
$pkg    = "com.xuper.crystaljnc"
$act    = "com.interactive.brasiliptv.ui.activity.WelcomeActivity"
$apk    = Join-Path $root "app\XuperCrystalMod-v2.apk"
$tvSh   = Join-Path $root "tools\apply_tv.sh"

function Fail($msg) {
    Write-Host ""
    Write-Host "ERROR: $msg" -ForegroundColor Red
    if (-not $KeepConsole) { Start-Sleep -Seconds 8 }
    exit 1
}

function Adb { & $adb -s $serial @args }

if (-not (Test-Path $adb)) { Fail "Falta el SDK de Android. Ejecuta primero: tools\install.ps1" }
if (-not (Test-Path $apk)) { Fail "No encuentro el APK en: $apk" }

# --- 1. Crear el AVD si no existe ---
$avdDir = Join-Path $env:USERPROFILE ".android\avd\$avd.avd"
if (-not (Test-Path (Join-Path $avdDir "config.ini"))) {
    Write-Host "Primera ejecucion: creando el dispositivo virtual..."
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root "tools\create_avd.ps1")
}

& $adb start-server | Out-Null

# --- 2. Arrancar el emulador si no esta corriendo ---
$state = (Adb get-state 2>$null)
if ($state -ne "device") {
    Write-Host "Arrancando Xuper Crystal PC..."
    Start-Process -FilePath $emu -ArgumentList @(
        "-avd", $avd, "-gpu", "host", "-no-boot-anim",
        "-netdelay", "none", "-netspeed", "full"
    ) -WorkingDirectory (Split-Path $emu) | Out-Null
}

# --- 3. Esperar adb ---
$sw = [Diagnostics.Stopwatch]::StartNew()
while ($sw.Elapsed.TotalSeconds -lt 120) {
    $state = (Adb get-state 2>$null)
    if ($state -eq "device") { break }
    Start-Sleep -Milliseconds 500
}
if ($state -ne "device") { Fail "El emulador no arranco. Revisa la virtualizacion (WHPX)." }

# --- 4. Perfil TV (una vez por arranque de Android) ---
$feat = (Adb shell "pm list features 2>/dev/null | grep -c 'android.hardware.type.television'" 2>$null)
if (-not $feat -or $feat.Trim() -ne "1") {
    Write-Host "Aplicando perfil de TV..."
    Adb root | Out-Null
    Start-Sleep -Seconds 3
    Adb wait-for-device
    $tvShUnix = $tvSh -replace '\\', '/'
    Adb push $tvShUnix /data/local/tmp/apply_tv.sh | Out-Null
    Adb shell "chmod 755 /data/local/tmp/apply_tv.sh; sh /data/local/tmp/apply_tv.sh" | Out-Host

    # La SystemUI de TV de esta imagen esta rota: la app es a pantalla completa.
    Adb shell "pm disable-user --user 0 com.android.systemui" | Out-Null

    Write-Host "Reiniciando el framework de Android..."
    Adb shell "stop; sleep 2; start" | Out-Null

    $sw = [Diagnostics.Stopwatch]::StartNew()
    $ok = $false
    while ($sw.Elapsed.TotalSeconds -lt 120) {
        $f = (Adb shell "pm list features 2>/dev/null | grep -c 'android.hardware.type.television'" 2>$null)
        if ($f -and $f.Trim() -eq "1") { $ok = $true; break }
        Start-Sleep -Seconds 3
    }
    if (-not $ok) { Fail "No se pudo activar el perfil de TV." }
}

# --- 5. Esperar el arranque completo ---
$sw = [Diagnostics.Stopwatch]::StartNew()
while ($sw.Elapsed.TotalSeconds -lt 180) {
    $boot = (Adb shell getprop sys.boot_completed 2>$null)
    if ($boot -and $boot.Trim() -eq "1") { break }
    Start-Sleep -Seconds 1
}

# --- 5.5. VPN (la app necesita salir por Canada) ---
$vpnUp = (Adb shell "ip addr show tun0 2>/dev/null | grep -c 'inet '" 2>$null)
if (-not $vpnUp -or $vpnUp.Trim() -eq "0") {
    $hasVpn = (Adb shell "pm path com.windscribe.vpn" 2>$null)
    if ($hasVpn) {
        Write-Host "VPN no activa: abriendo Windscribe en el emulador..."
        Adb shell "monkey -p com.windscribe.vpn -c android.intent.category.LAUNCHER 1" | Out-Null
        try {
            Add-Type -AssemblyName System.Windows.Forms
            [System.Windows.Forms.MessageBox]::Show(
                "Xuper necesita la VPN en Canada.`n`nSe abrio Windscribe en el emulador: inicia sesion (si hace falta), elegi Canada y conecta.`n`nDespues volve a abrir Xuper Crystal PC.",
                "XuperTV PC") | Out-Null
        } catch { }
        exit 0
    } else {
        Write-Host "AVISO: Windscribe no esta instalado en el emulador. Ejecuta tools\install_vpn.ps1"
    }
}

# --- 6. Instalar el APK si no esta ---
$installed = (Adb shell pm path $pkg 2>$null)
if ($Reinstall -or -not $installed) {
    Write-Host "Instalando Xuper Crystal Mod..."
    Adb install -r -g ($apk -replace '\\','/') | Out-Host
    if ($LASTEXITCODE -ne 0) { Fail "Fallo la instalacion del APK." }
}

# --- 7. Abrir la app ---
Adb shell "am start -n $pkg/$act" | Out-Host

# --- 8. Pantalla completa (F11) ---
if (-not $Windowed) {
    Start-Sleep -Seconds 2
    try {
        Add-Type -AssemblyName Microsoft.VisualBasic, System.Windows.Forms
        $p = Get-Process qemu-system-x86_64 -ErrorAction SilentlyContinue |
             Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
        if ($p) {
            [Microsoft.VisualBasic.Interaction]::AppActivate($p.Id) | Out-Null
            Start-Sleep -Milliseconds 400
            [System.Windows.Forms.SendKeys]::SendWait("{F11}")
        }
    } catch { }
}

if ($KeepConsole) { Read-Host "Enter para cerrar" }
