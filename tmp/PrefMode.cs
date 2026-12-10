using System;
using System.Runtime.InteropServices;

public static class PrefMode {
  [StructLayout(LayoutKind.Sequential)] public struct LUID { public uint LowPart; public int HighPart; }
  [StructLayout(LayoutKind.Sequential)] public struct RATIONAL { public uint Numerator, Denominator; }
  [StructLayout(LayoutKind.Sequential)] public struct MODE_INFO {
    public uint infoType, id; public LUID adapterId; public uint id2;
    public RATIONAL hTiming, vTiming, hSyncNum, vSyncNum;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst=128)] public string modeInfoId;
    public uint bpp;
  }
  [StructLayout(LayoutKind.Sequential)] public struct PATH_INFO {
    public LUID adapterId; public uint id;
    public uint sourceAdapterId_lo, sourceAdapterId_hi, sourceId, sourceModeInfoIdx, sourceStatusFlags;
    public uint targetAdapterId_lo, targetAdapterId_hi, targetId, targetModeInfoIdx, targetOutputTechnology;
    public uint targetRotation, targetScaling;
    public RATIONAL targetRefreshRate;
    public uint targetScanLineOrdering, targetAvailable, targetTechnologyType;
    public uint flags;
  }
  [StructLayout(LayoutKind.Sequential)] public struct DEVINFO_HEADER { public uint type, size; public LUID adapterId; public uint id; }
  [StructLayout(LayoutKind.Sequential)] public struct TARGET_PREFERRED_MODE {
    public DEVINFO_HEADER header; public MODE_INFO modeInfo;
  }
  [StructLayout(LayoutKind.Sequential)] public struct TARGET_VIDEO_SIGNAL {
    public DEVINFO_HEADER header; public ulong pixelRate;
    public RATIONAL hSyncFreq, vSyncFreq, activeSize, totalSize;
    public uint videoStandard, scanLineOrdering;
  }
  [StructLayout(LayoutKind.Sequential)] public struct SOURCE_MODE_NAME {
    public DEVINFO_HEADER header;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst=16)] public string viewGdiDeviceName;
  }
  [DllImport("user32.dll")] static extern int GetDisplayConfigBufferSizes(uint flags, out uint numPath, out uint numMode);
  [DllImport("user32.dll")] static extern int QueryDisplayConfig(uint flags, ref uint numPath, [Out] PATH_INFO[] paths, ref uint numMode, [Out] MODE_INFO[] modes, [Out] MODE_INFO[] current);
  [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(ref TARGET_PREFERRED_MODE req);
  [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(ref TARGET_VIDEO_SIGNAL req);
  [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(ref SOURCE_MODE_NAME req);

  public static string Run() {
    var sb = new System.Text.StringBuilder();
    uint numPath, numMode;
    int r = GetDisplayConfigBufferSizes(2, out numPath, out numMode);
    sb.AppendLine("GetDisplayConfigBufferSizes=" + r + " paths=" + numPath + " modes=" + numMode);
    var paths = new PATH_INFO[numPath];
    var modes = new MODE_INFO[numMode];
    var current = new MODE_INFO[numMode];
    r = QueryDisplayConfig(2, ref numPath, paths, ref numMode, modes, current);
    sb.AppendLine("QueryDisplayConfig=" + r);
    for (int i = 0; i < numPath; i++) {
      var p = paths[i];
      var smn = new SOURCE_MODE_NAME();
      smn.header.type = 1; smn.header.size = (uint)Marshal.SizeOf(typeof(SOURCE_MODE_NAME));
      smn.header.adapterId = p.adapterId; smn.header.id = p.sourceId;
      int rr = DisplayConfigGetDeviceInfo(ref smn);
      sb.AppendLine("sourceDevice=" + (rr == 0 ? smn.viewGdiDeviceName : "err" + rr));
      var cm = current[i];
      sb.AppendLine("  currentMode: " + cm.hTiming.Numerator + "x" + cm.hTiming.Denominator + " @ " + (cm.vSyncNum.Denominator != 0 ? (double)cm.vSyncNum.Numerator/cm.vSyncNum.Denominator : 0) + "Hz");
      var pm = new TARGET_PREFERRED_MODE();
      pm.header.type = 4; pm.header.size = (uint)Marshal.SizeOf(typeof(TARGET_PREFERRED_MODE));
      pm.header.adapterId = cm.adapterId; pm.header.id = cm.id;
      rr = DisplayConfigGetDeviceInfo(ref pm);
      if (rr == 0) {
        var mi = pm.modeInfo;
        sb.AppendLine("  PREFERRED(native): " + mi.hTiming.Numerator + "x" + mi.hTiming.Denominator
          + " @ " + (mi.vSyncNum.Denominator != 0 ? (double)mi.vSyncNum.Numerator/mi.vSyncNum.Denominator : 0) + "Hz bpp=" + mi.bpp);
      } else sb.AppendLine("  PREFERRED query err " + rr);
      var tv = new TARGET_VIDEO_SIGNAL();
      tv.header.type = 2; tv.header.size = (uint)Marshal.SizeOf(typeof(TARGET_VIDEO_SIGNAL));
      tv.header.adapterId = cm.adapterId; tv.header.id = cm.id;
      rr = DisplayConfigGetDeviceInfo(ref tv);
      if (rr == 0) {
        sb.AppendLine("  targetSignal: active=" + tv.activeSize.Numerator + "x" + tv.activeSize.Denominator
          + " total=" + tv.totalSize.Numerator + "x" + tv.totalSize.Denominator
          + " pixelRate=" + tv.pixelRate);
      }
    }
    return sb.ToString();
  }
}
