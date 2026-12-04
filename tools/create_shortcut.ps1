# Crea el acceso directo "Xuper Crystal PC" en el Escritorio
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$desktop = [Environment]::GetFolderPath("Desktop")
$lnkPath = Join-Path $desktop "Xuper Crystal PC.lnk"

$ws = New-Object -ComObject WScript.Shell
$lnk = $ws.CreateShortcut($lnkPath)
$lnk.TargetPath       = Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe"
$lnk.Arguments        = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + (Join-Path $root "XuperCrystal.ps1") + '"'
$lnk.WorkingDirectory = $root
$lnk.IconLocation     = Join-Path $root "icon.ico"
$lnk.Description      = "Xuper Crystal Mod en el PC (raton + teclado)"
$lnk.WindowStyle      = 7
$lnk.Save()

Write-Host "Acceso directo creado: $lnkPath"
