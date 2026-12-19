param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("battery", "coding", "gaming")]
    [string]$Mode
)

$balanced = "381b4222-f694-41f0-9685-ff5bb260df2e"

# Ensure Balanced base scheme is active so Windows 11 Power Mode overlays work properly
powercfg /setactive $balanced | Out-Null

# Load native APIs for Power Overlay + Display Refresh Rate
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public class ModeSwitcher {
    [DllImport("powrprof.dll", EntryPoint = "PowerSetActiveOverlayScheme")]
    public static extern uint PowerSetActiveOverlayScheme(Guid OverlaySchemeGuid);

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Ansi)]
    public struct DEVMODE {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
        public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra;
        public int dmFields, dmPositionX, dmPositionY, dmDisplayOrientation, dmDisplayFixedOutput;
        public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
        public short dmLogPixels;
        public int dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency;
    }

    const int ENUM_CURRENT_SETTINGS = -1;
    const int DM_DISPLAYFREQUENCY = 0x400000;
    const int CDS_UPDATEREGISTRY = 0x01;

    [DllImport("user32.dll")]
    public static extern bool EnumDisplaySettings(string deviceName, int modeNum, ref DEVMODE devMode);

    [DllImport("user32.dll")]
    public static extern int ChangeDisplaySettings(ref DEVMODE devMode, int flags);

    public static void SetRefreshRate(int targetHz) {
        DEVMODE dm = new DEVMODE();
        dm.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
        if (EnumDisplaySettings(null, ENUM_CURRENT_SETTINGS, ref dm)) {
            if (dm.dmDisplayFrequency == targetHz) return;
            dm.dmDisplayFrequency = targetHz;
            dm.dmFields = DM_DISPLAYFREQUENCY;
            ChangeDisplaySettings(ref dm, CDS_UPDATEREGISTRY);
        }
    }
}
"@

switch ($Mode) {
    "battery" {
        # Best Power Efficiency overlay
        [ModeSwitcher]::PowerSetActiveOverlayScheme([Guid]"961cc777-2547-4f9d-8174-7d86181b8a7a") | Out-Null
        # CPU: 5% min, 75% max on battery / 80% plugged in, Turbo Boost Disabled (0)
        powercfg /setdcvalueindex $balanced SUB_PROCESSOR PROCTHROTTLEMIN 5 | Out-Null
        powercfg /setacvalueindex $balanced SUB_PROCESSOR PROCTHROTTLEMIN 5 | Out-Null
        powercfg /setdcvalueindex $balanced SUB_PROCESSOR PROCTHROTTLEMAX 75 | Out-Null
        powercfg /setacvalueindex $balanced SUB_PROCESSOR PROCTHROTTLEMAX 80 | Out-Null
        powercfg /setdcvalueindex $balanced SUB_PROCESSOR PERFBOOSTMODE 0 | Out-Null
        powercfg /setacvalueindex $balanced SUB_PROCESSOR PERFBOOSTMODE 0 | Out-Null
        # PCIe ASPM: Maximum power savings (2)
        powercfg /setdcvalueindex $balanced SUB_PCIEXPRESS ASPM 2 | Out-Null
        powercfg /setacvalueindex $balanced SUB_PCIEXPRESS ASPM 2 | Out-Null
        # Energy saver at 30%
        powercfg /setdcvalueindex $balanced SUB_ENERGYSAVER ESBATTTHRESHOLD 30 | Out-Null
        powercfg /setactive $balanced | Out-Null
        # 60 Hz display
        [ModeSwitcher]::SetRefreshRate(60)
    }
    "coding" {
        # Balanced overlay
        [ModeSwitcher]::PowerSetActiveOverlayScheme([Guid]"00000000-0000-0000-0000-000000000000") | Out-Null
        # CPU: 5% min, 95% DC / 100% AC, Efficient Enabled boost (4)
        powercfg /setdcvalueindex $balanced SUB_PROCESSOR PROCTHROTTLEMIN 5 | Out-Null
        powercfg /setacvalueindex $balanced SUB_PROCESSOR PROCTHROTTLEMIN 5 | Out-Null
        powercfg /setdcvalueindex $balanced SUB_PROCESSOR PROCTHROTTLEMAX 95 | Out-Null
        powercfg /setacvalueindex $balanced SUB_PROCESSOR PROCTHROTTLEMAX 100 | Out-Null
        powercfg /setdcvalueindex $balanced SUB_PROCESSOR PERFBOOSTMODE 4 | Out-Null
        powercfg /setacvalueindex $balanced SUB_PROCESSOR PERFBOOSTMODE 4 | Out-Null
        # PCIe ASPM: Moderate DC (1), Off AC (0)
        powercfg /setdcvalueindex $balanced SUB_PCIEXPRESS ASPM 1 | Out-Null
        powercfg /setacvalueindex $balanced SUB_PCIEXPRESS ASPM 0 | Out-Null
        powercfg /setactive $balanced | Out-Null
        # 144 Hz display
        [ModeSwitcher]::SetRefreshRate(144)
    }
    "gaming" {
        # Best Performance overlay
        [ModeSwitcher]::PowerSetActiveOverlayScheme([Guid]"ded574b5-45a0-4f42-8737-46345c09c238") | Out-Null
        # CPU: 5% min, 100% max AC & DC, Aggressive boost (2)
        powercfg /setdcvalueindex $balanced SUB_PROCESSOR PROCTHROTTLEMIN 5 | Out-Null
        powercfg /setacvalueindex $balanced SUB_PROCESSOR PROCTHROTTLEMIN 5 | Out-Null
        powercfg /setdcvalueindex $balanced SUB_PROCESSOR PROCTHROTTLEMAX 100 | Out-Null
        powercfg /setacvalueindex $balanced SUB_PROCESSOR PROCTHROTTLEMAX 100 | Out-Null
        powercfg /setdcvalueindex $balanced SUB_PROCESSOR PERFBOOSTMODE 2 | Out-Null
        powercfg /setacvalueindex $balanced SUB_PROCESSOR PERFBOOSTMODE 2 | Out-Null
        # PCIe ASPM: Off (0)
        powercfg /setdcvalueindex $balanced SUB_PCIEXPRESS ASPM 0 | Out-Null
        powercfg /setacvalueindex $balanced SUB_PCIEXPRESS ASPM 0 | Out-Null
        powercfg /setactive $balanced | Out-Null
        # 144 Hz display
        [ModeSwitcher]::SetRefreshRate(144)
    }
}
