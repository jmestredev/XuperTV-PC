# ============================================================
#  Xuper Crystal Mod - Edicion PC
#  Crea (o recrea) el dispositivo virtual Android para el APK.
#  No necesita permisos de administrador.
# ============================================================
$ErrorActionPreference = "Stop"

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$sdk  = Join-Path $env:LOCALAPPDATA "Android\Sdk"

$avdName  = "XuperCrystal"
$imageRel = "system-images\android-30\google_apis\x86_64\"
$imageDir = Join-Path $sdk $imageRel
$avdHome  = Join-Path $env:USERPROFILE ".android\avd"
$avdDir   = Join-Path $avdHome "$avdName.avd"

if (-not (Test-Path (Join-Path $imageDir "system.img"))) {
    throw "Falta la imagen de Android: $imageDir  (ejecuta tools\sdk_install.bat)"
}

New-Item -ItemType Directory -Force -Path $avdHome | Out-Null
if (Test-Path $avdDir) { Remove-Item $avdDir -Recurse -Force }
New-Item -ItemType Directory -Force -Path $avdDir | Out-Null

$config = @"
avd.ini.encoding=UTF-8
AvdId=$avdName
avd.ini.displayname=Xuper Crystal PC
avd.ini.orientation=landscape
abi.type=x86_64
hw.cpu.arch=x86_64
hw.cpu.ncore=4
hw.ramSize=4096
vm.heapSize=576
hw.lcd.width=1920
hw.lcd.height=1080
hw.lcd.density=320
hw.lcd.vsync=60
hw.keyboard=yes
hw.mainKeys=no
hw.dPad=yes
hw.trackBall=no
hw.gps=no
hw.accelerometer=yes
hw.gyroscope=no
hw.sensors.proximity=no
hw.camera.back=none
hw.camera.front=none
hw.audioInput=no
hw.audioOutput=yes
hw.sdCard=yes
sdcard.size=2048M
hw.gpu.enabled=yes
hw.gpu.mode=host
disk.dataPartition.size=8192M
disk.cachePartition.size=1024M
image.sysdir.1=$imageRel
tag.id=google_apis
tag.display=Google APIs
tag.displaynames=Google APIs
tag.ids=google_apis
skin.dynamic=yes
skin.name=1920x1080
skin.path=_no_skin
showDeviceFrame=no
PlayStore.enabled=false
fastboot.forceColdBoot=no
fastboot.forceFastBoot=no
firstboot.bootFromDownloadableSnapshot=no
"@
Set-Content -Path (Join-Path $avdDir "config.ini") -Value $config -Encoding ASCII

$ini = @"
avd.ini.encoding=UTF-8
path=$avdDir
path.rel=avd\$avdName.avd
target=android-30
"@
Set-Content -Path (Join-Path $avdHome "$avdName.ini") -Value $ini -Encoding ASCII

Write-Host "AVD '$avdName' listo en $avdDir"
