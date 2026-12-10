$ErrorActionPreference='Stop'
Add-Type @"
using System;
using System.Runtime.InteropServices;
public struct LUID { public uint LowPart; public int HighPart; }
public struct DISPLAYCONFIG_RATIONAL { public uint Numerator; public uint Denominator; }
[StructLayout(LayoutKind.Sequential)]
public struct DISPLAYCONFIG_MODE_INFO {
  public uint infoType; public uint id; public LUID adapterId; public uint id2;
  public DISPLAYCONFIG_RATIONAL hTimingInfo;
  public DISPLAYCONFIG_RATIONAL vTimingInfo;
  public DISPLAYCONFIG_RATIONAL hSyncFreqNumerator;
  public DISPLAYCONFIG_RATIONAL vSyncFreqNumerator;
  [MarshalAs(UnmanagedType.ByValTStr, SizeConst=128)] public string modeInfoId;
  public uint bpp;
}
[StructLayout(LayoutKind.Sequential)]
public struct DISPLAYCONFIG_DEVICE_INFO_HEADER { public uint type; public uint size; public LUID adapterId; public uint id; }
[StructLayout(LayoutKind.Sequential)]
public struct DISPLAYCONFIG_SOURCE_MODE_NAME {
  public DISPLAYCONFIG_DEVICE_INFO_HEADER header;
  [MarshalAs(UnmanagedType.ByValTStr, SizeConst=16)] public string viewGdiDeviceName;
}
[StructLayout(LayoutKind.Sequential)]
public struct DISPLAYCONFIG_TARGET_MODE_NAME {
  public DISPLAYCONFIG_DEVICE_INFO_HEADER header;
  public DISPLAYCONFIG_RATIONAL targetVideoSignalInfo;
}
[StructLayout(LayoutKind.Sequential)]
public struct DISPLAYCONFIG_VIDEO_SIGNAL_INFO {
  public ulong pixelRate;
  public DISPLAYCONFIG_RATIONAL hSyncFreq; public DISPLAYCONFIG_RATIONAL vSyncFreq;
  public DISPLAYCONFIG_RATIONAL activeSize; public DISPLAYCONFIG_RATIONAL totalSize;
  public uint videoStandard; public uint scanLineOrdering;
}
[StructLayout(LayoutKind.Sequential)]
public struct DISPLAYCONFIG_TARGET_PREFERRED_MODE {
  public DISPLAYCONFIG_DEVICE_INFO_HEADER header;
  public DISPLAYCONFIG_MODE_INFO modeInfo;
}
public class DC {
  [DllImport("user32.dll")] public static extern int GetDisplayConfigBufferSizes(uint flags, out uint numPath, out uint numMode);
  [DllImport("user32.dll")] public static extern int QueryDisplayConfig(uint flags, ref uint numPath, IntPtr pathInfo, ref uint numMode, IntPtr modeInfo, IntPtr currentMode);
  [DllImport("user32.dll")] public static extern int DisplayConfigGetDeviceInfo(IntPtr request);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int ChangeDisplaySettingsExW(string deviceName, IntPtr devMode, IntPtr hwnd, int flags, IntPtr param);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern bool EnumDisplayDevicesW(string device, uint index, IntPtr dd, uint flags);
}
"@
$QDC_ONLY_ACTIVE = 2
$numPath=0; $numMode=0
[void][DC]::GetDisplayConfigBufferSizes($QDC_ONLY_ACTIVE, [ref]$numPath, [ref]$numMode)
$pathSize = 92; $modeSize = 76
$paths = [IntPtr]::Zero; $modes = [IntPtr]::Zero
$paths = [System.Runtime.InteropServices.Marshal]::AllocHGlobal($numPath * $pathSize)
$modes = [System.Runtime.InteropServices.Marshal]::AllocHGlobal($numMode * $modeSize)
$cur = [System.Runtime.InteropServices.Marshal]::AllocHGlobal($numMode * $modeSize)
$curSize = $modeSize
$r = [DC]::QueryDisplayConfig($QDC_ONLY_ACTIVE, [ref]$numPath, $paths, [ref]$numMode, $modes, $cur)
Write-Output "QueryDisplayConfig -> $r  paths=$numPath modes=$numMode"
for ($i=0; $i -lt $numPath; $i++) {
  $p = [System.Runtime.InteropServices.Marshal]::PtrToStructure($paths + $i*$pathSize, [type][DC+DISPLAYCONFIG_MODE_INFO])
  # use the source device name
  $hdrSize = [System.Runtime.InteropServices.Marshal]::SizeOf([type][DC+DISPLAYCONFIG_DEVICE_INFO_HEADER])
  $req = [System.Runtime.InteropServices.Marshal]::AllocHGlobal($hdrSize + 64)
  $hdr = New-Object DC+DISPLAYCONFIG_DEVICE_INFO_HEADER
  $hdr.type = 1  # SOURCE_MODE_NAME
  $hdr.size = [uint32]($hdrSize + 64)
  $hdr.adapterId = $p.adapterId; $hdr.id = $p.id
  [System.Runtime.InteropServices.Marshal]::StructureToPtr($hdr, $req, $false)
  [void][DC]::DisplayConfigGetDeviceInfo($req)
  $smn = [System.Runtime.InteropServices.Marshal]::PtrToStructure($req, [type][DC+DISPLAYCONFIG_SOURCE_MODE_NAME])
  Write-Output ("Path {0}: source device = {1}" -f $i, $smn.viewGdiDeviceName)
  # current mode info from cur array
  $cm = [System.Runtime.InteropServices.Marshal]::PtrToStructure($cur + $i*$curSize, [type][DC+DISPLAYCONFIG_MODE_INFO])
  Write-Output ("  current: {0} x {1} @ {2}/{3} Hz  pixelRate={4}" -f $cm.hTimingInfo.Numerator, $cm.hTimingInfo.Denominator, $cm.vSyncFreq.Numerator, $cm.vSyncFreq.Denominator, $cm.hSyncFreqNumerator.Numerator)
  # preferred mode of the target
  $req2 = [System.Runtime.InteropServices.Marshal]::AllocHGlobal($hdrSize + 300)
  $hdr2 = New-Object DC+DISPLAYCONFIG_DEVICE_INFO_HEADER
  $hdr2.type = 4  # TARGET_PREFERRED_MODE
  $hdr2.size = [uint32]($hdrSize + 300)
  $hdr2.adapterId = $cm.adapterId; $hdr2.id = $cm.id
  [System.Runtime.InteropServices.Marshal]::StructureToPtr($hdr2, $req2, $false)
  $rr = [DC]::DisplayConfigGetDeviceInfo($req2)
  if ($rr -eq 0) {
    $pm = [System.Runtime.InteropServices.Marshal]::PtrToStructure($req2, [type][DC+DISPLAYCONFIG_TARGET_PREFERRED_MODE])
    $mi = $pm.modeInfo
    Write-Output ("  PREFERRED (EDID native): {0} x {1} @ {2}/{3} Hz  bpp={4}" -f $mi.hTimingInfo.Numerator, $mi.hTimingInfo.Denominator, $mi.vSyncFreq.Numerator, $mi.vSyncFreq.Denominator, $mi.bpp)
  } else {
    Write-Output "  PREFERRED query failed: $rr"
  }
  # target video signal info
  $req3 = [System.Runtime.InteropServices.Marshal]::AllocHGlobal($hdrSize + 80)
  $hdr3 = New-Object DC+DISPLAYCONFIG_DEVICE_INFO_HEADER
  $hdr3.type = 2  # TARGET_VIDEO_SIGNAL_INFO
  $hdr3.size = [uint32]($hdrSize + 80)
  $hdr3.adapterId = $cm.adapterId; $hdr3.id = $cm.id
  [System.Runtime.InteropServices.Marshal]::StructureToPtr($hdr3, $req3, $false)
  $rr3 = [DC]::DisplayConfigGetDeviceInfo($req3)
  if ($rr3 -eq 0) {
    $vs = [System.Runtime.InteropServices.Marshal]::PtrToStructure($req3, [type][DC+DISPLAYCONFIG_VIDEO_SIGNAL_INFO])
    Write-Output ("  target signal: activeSize={0}x{1} totalSize={2}x{3} pixelRate={4}" -f $vs.activeSize.Numerator,$vs.activeSize.Denominator,$vs.totalSize.Numerator,$vs.totalSize.Denominator,$vs.pixelRate)
  }
}
