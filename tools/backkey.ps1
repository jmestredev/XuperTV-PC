# Puente de teclado: Esc -> BACK de Android mientras el emulador esta en primer plano.
# Se lanza desde XuperCrystal.ps1 y muere cuando el emulador se cierra.
param(
    [Parameter(Mandatory = $true)][int]$EmulatorPid,
    [string]$Serial = "emulator-5554"
)

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class XKey {
    [DllImport("user32.dll")] public static extern short GetAsyncKeyState(int vKey);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint pid);
}
"@

$adb = Join-Path $env:LOCALAPPDATA "Android\Sdk\platform-tools\adb.exe"
$VK_ESCAPE = 0x1B
$VK_BACKSPACE = 0x08

while (Get-Process -Id $EmulatorPid -ErrorAction SilentlyContinue) {
    $fg = [XKey]::GetForegroundWindow()
    [uint32]$fgPid = 0
    [void][XKey]::GetWindowThreadProcessId($fg, [ref]$fgPid)

    if ($fgPid -eq $EmulatorPid) {
        foreach ($vk in @($VK_ESCAPE, $VK_BACKSPACE)) {
            if ([XKey]::GetAsyncKeyState($vk) -band 0x8000) {
                & $adb -s $Serial shell input keyevent 4 2>$null | Out-Null
                # esperar a que se suelte para no repetir
                while (([XKey]::GetAsyncKeyState($vk)) -band 0x8000) { Start-Sleep -Milliseconds 40 }
            }
        }
    }
    Start-Sleep -Milliseconds 35
}
