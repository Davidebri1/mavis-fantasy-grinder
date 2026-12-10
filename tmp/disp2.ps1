$ErrorActionPreference='SilentlyContinue'
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class D2 {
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
}
"@
$sz = [System.Runtime.InteropServices.Marshal]::SizeOf([type]'D2+DEVMODE')
$modes = @()
$d = New-Object D2+DEVMODE
$d.dmSize = $sz
$idx = 0
while ([D2]::EnumDisplaySettings("\\.\DISPLAY1", $idx, [ref]$d)) {
  $modes += [pscustomobject]@{W=$d.dmPelsWidth;H=$d.dmPelsHeight;Hz=$d.dmDisplayFrequency;Bpp=$d.dmBitsPerPel;Orient=$d.dmDisplayOrientation}
  $idx++
  $d = New-Object D2+DEVMODE; $d.dmSize = $sz
  if ($idx -gt 500) { break }
}
Write-Output "Total modes enumerated: $($modes.Count)"
Write-Output "=== ALL DISTINCT (WxH) with max Hz ==="
$modes | Group-Object W,H | ForEach-Object {
  $g = $_.Group | Sort-Object Hz -Descending | Select-Object -First 1
  [pscustomobject]@{Res="$($g.W)x$($g.H)"; MaxHz=$g.Hz; Orient=$g.Orient}
} | Sort-Object {[int](($_.Res -split 'x')[0]) * [int](($_.Res -split 'x')[1])} -Descending | Format-Table -AutoSize | Out-String
