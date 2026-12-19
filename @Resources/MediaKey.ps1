param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("prev", "playpause", "next")]
    [string]$Action
)

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class MediaKeys {
    [DllImport("user32.dll")]
    public static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, UIntPtr dwExtraInfo);
    public static void Tap(byte vk) {
        keybd_event(vk, 0, 0, UIntPtr.Zero);
        keybd_event(vk, 0, 2, UIntPtr.Zero);
    }
}
"@

switch ($Action) {
    "prev"      { [MediaKeys]::Tap(0xB1) }
    "playpause" { [MediaKeys]::Tap(0xB3) }
    "next"      { [MediaKeys]::Tap(0xB0) }
}
