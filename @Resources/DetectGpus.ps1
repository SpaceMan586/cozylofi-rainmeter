Add-Type -TypeDefinition @"
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public class DxgiLuid {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct DXGI_ADAPTER_DESC1 {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string Description;
        public uint VendorId, DeviceId, SubSysId, Revision;
        public UIntPtr DedicatedVideoMemory, DedicatedSystemMemory, SharedSystemMemory;
        public uint LuidLow;
        public int LuidHigh;
        public uint Flags;
    }
    [ComImport, Guid("770aae78-f26f-4dba-a829-253c83d1b387"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    public interface IDXGIFactory1 {
        void _0(); void _1(); void _2(); void _3(); void _4(); void _5(); void _6(); void _7(); void _8();
        [PreserveSig] int EnumAdapters1(uint i, out IDXGIAdapter1 a);
    }
    [ComImport, Guid("29038f61-3839-4626-91fd-086879011a05"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    public interface IDXGIAdapter1 {
        void _0(); void _1(); void _2(); void _3(); void _4(); void _5(); void _6();
        [PreserveSig] int GetDesc1(out DXGI_ADAPTER_DESC1 d);
    }
    [DllImport("dxgi.dll")] static extern int CreateDXGIFactory1(ref Guid riid, out IDXGIFactory1 f);
    public static Dictionary<string, string> GetLuids() {
        var res = new Dictionary<string, string>();
        Guid g = new Guid("770aae78-f26f-4dba-a829-253c83d1b387");
        IDXGIFactory1 f; CreateDXGIFactory1(ref g, out f);
        IDXGIAdapter1 a; uint i = 0;
        while (f.EnumAdapters1(i++, out a) == 0) {
            DXGI_ADAPTER_DESC1 d; a.GetDesc1(out d);
            string luid = string.Format("luid_0x{0:x8}_0x{1:x8}", d.LuidHigh, d.LuidLow);
            if (d.VendorId == 0x8086 && !res.ContainsKey("Intel")) res["Intel"] = luid;
            if (d.VendorId == 0x10DE && !res.ContainsKey("Nvidia")) res["Nvidia"] = luid;
        }
        return res;
    }
}
"@

$luids = [DxgiLuid]::GetLuids()
$intel = if ($luids.ContainsKey("Intel")) { $luids["Intel"] } else { "luid_0x00000000_0x00000000" }
$nvidia = if ($luids.ContainsKey("Nvidia")) { $luids["Nvidia"] } else { "luid_0x00000000_0x00000000" }

$outFile = Join-Path $PSScriptRoot "GpuLuids.inc"
$newContent = "[Variables]`r`nIntelLuid=$intel`r`nNvidiaLuid=$nvidia`r`n"
$oldContent = if (Test-Path $outFile) { [System.IO.File]::ReadAllText($outFile) } else { "" }

if ($oldContent -ne $newContent) {
    [System.IO.File]::WriteAllText($outFile, $newContent, [System.Text.Encoding]::UTF8)
    & "C:\Program Files\Rainmeter\Rainmeter.exe" "!Refresh" "CozyLofi\SystemCard"
}
