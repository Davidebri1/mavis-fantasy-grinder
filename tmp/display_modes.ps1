$ErrorActionPreference='SilentlyContinue'
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Disp {
  [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Ansi)]
  public struct DEVMODE {
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string dmDeviceName;
    public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra;
    public int dmFields;
    public int dmPositionX, dmPositionY;
    public int dmDisplayOrientation, dmDisplayFixedOutput;
    public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string dmFormName;
    public short dmLogPixels;
    public int dmBitsPerPel, dmPelsWidth, dmPelsHeight;
    public int dmDisplayFlags, dmDisplayFrequency;
    public int dmICMMethod, dmICMIntent, dmMediaType, dmDitherType, dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
  }
  [DllImport("user32.dll", CharSet=CharSet.Ansi)]
  public static extern bool EnumDisplaySettings(string dev, int mode, ref DEVMODE dm);
  [DllImport("user32.dll", CharSet=CharSet.Ansi)]
  public static extern int ChangeDisplaySettingsEx(string dev, ref DEVMODE dm, IntPtr hwnd, int flags, IntPtr lParam);
  [DllImport("user32.dll", CharSet=CharSet.Ansi)]
  public static extern bool EnumDisplayDevices(string dev, uint iDevNum, IntPtr dd, uint flags);
  [DllImport("user32.dll", CharSet=CharSet.Ansi)]
  public static extern int ChangeDisplaySettings(ref DEVMODE dm, int flags);
}
"@
Write-Output "=== CURRENT VIDEO CONTROLLERS ==="
Get-CimInstance Win32_VideoController | Select-Object Name, CurrentHorizontalResolution, CurrentVerticalResolution, CurrentRefreshRate, VideoModeDescription, MaxRefreshRate | Format-List | Out-String

Write-Output "=== MONITOR EDID / PANEL ==="
Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorID | ForEach-Object {
  $n = ($_.UserFriendlyName | Where-Object {$_ -ne 0} | ForEach-Object {[char]$_}) -join ''
  $m = ($_.ManufacturerName | Where-Object {$_ -ne 0} | ForEach-Object {[char]$_}) -join ''
  "$m | $n | Serial=$($_.SerialNumberID -join '')"
}
Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorBasicDisplayParams | Select-Object InstanceName, MaxHorizontalImageSize, MaxVerticalImageSize, VideoInputType | Format-List | Out-String

Write-Output "=== ENUMERATED MODES ==="
$dm = New-Object Disp+DEVMODE
$dm.dmSize = [System.Runtime.InteropServices.Marshal]::SizeOf($dm)
$devices = @()
$i = 0
while ([Disp]::EnumDisplayDevices($null, $i, [IntPtr]::Zero, 0)) {
  $dd = New-Object Disp+DEVMODE 2>$null
  $i++
  if ($i -gt 5) { break }
}
# enumerate via simpler approach: try DISPLAY1..DISPLAY3
foreach ($dn in @("\.DISPLAY1","\.DISPLAY2","\.DISPLAY3")) {
  $modes = @()
  $idx = 0
  $d = New-Object Disp+DEVMODE
  $d.dmSize = [System.Runtime.InteropServices.Marshal]::SizeOf($d)
  while ([Disp]::EnumDisplaySettings($dn, $idx, [ref]$d)) {
    if ($d.dmPelsWidth -gt 0) {
      $modes += [pscustomobject]@{ W=$d.dmPelsWidth; H=$d.dmPelsHeight; Hz=$d.dmDisplayFrequency; Bpp=$d.dmBitsPerPel }
    }
    $idx++
    $d = New-Object Disp+DEVMODE
    $d.dmSize = [System.Runtime.InteropServices.Marshal]::SizeOf($d)
    if ($idx -gt 400) { break }
  }
  if ($modes.Count -gt 0) {
    $cur = $modes | Where-Object {$_.Hz -gt 1} | Sort-Object -Property @{e={$_.W*$_.H}} -Descending | Select-Object -First 1
    $maxhz = $modes | Sort-Object -Property @{e={$_.W*$_.H}} -Descending | Select-Object -First 8
    Write-Output "--- $dn : $($modes.Count) modes ---"
    $maxhz | Format-Table -AutoSize | Out-String
    Write-Output "Max by pixels: $($cur.W)x$($cur.H) @ $($cur.Hz)Hz"
  }
}
