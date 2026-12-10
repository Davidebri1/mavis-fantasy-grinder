import winreg, struct
key = winreg.OpenKey(winreg.HKEY_LOCAL_MACHINE, r"SYSTEM\CurrentControlSet\Enum\DISPLAY\LEN403D")
for i in range(winreg.QueryInfoKey(key)[0]):
    sub = winreg.OpenKey(key, winreg.EnumKey(key, i))
    try:
        dp = winreg.OpenKey(sub, r"Device Parameters")
        edid = winreg.QueryValueEx(dp, "EDID")[0]
    except Exception as e:
        continue
    b = bytes(edid)[:128]
    print("EDID block len", len(edid))
    for slot in range(3):
        o = 54 + slot*18
        d = b[o:o+18]
        if d[0:2] == b"\x00\x00" and d[2] == 0xFF:
            print(f"descriptor {slot+1}: DUMMY"); continue
        pc = d[0] | d[1]<<8
        ha = ((d[2] & 0xF0) << 4) | d[4]
        va = ((d[3] & 0xF0) << 4) | d[6]
        hb = ((d[2] & 0x0F) << 8) | d[5]
        vb = ((d[3] & 0x0F) << 8) | d[7]
        ht, vt = ha+hb, va+vb
        hsync = ((d[8] & 0xF8) << 5) | ((d[10] & 0xF8) << 2) | ((d[4] & 0x06) >> 1)
        vsync = ((d[8] & 0x07) << 7) | ((d[10] & 0x07) << 4) | ((d[5] & 0x38) >> 3) | ((d[7] & 0xC0) >> 6)
        htot = hsync + ht
        vtot = vsync + vt
        if pc == 0:
            print(f"descriptor {slot+1}: non-display (tag 0x{d[3]:02x})"); continue
        print(f"descriptor {slot+1}: {ha} x {va}  pixelclock={pc*10000/1e6:.2f}MHz  refresh~{pc*10000/(htot*vtot):.2f}Hz (h_tot={htot} v_tot={vtot})")
    print("established timings byte2 = 0x%02x -> 1920x1200@60 present: %s" % (b[0x21], bool(b[0x21] & 0x40)))
    # standard timings block
    print("--- standard timings (bytes 0x26-0x35) ---")
    for i in range(8):
        o = 0x26 + i*2
        if b[o] == 0x01 and b[o+1] == 0x01: continue
        if b[o:o+2] == b"\x01\x01": continue
        w = (b[o+1] + 99) * 8
        h = (b[o+1] & 0x0F) + 99
        ar = b[o] >> 6; rb = (b[o] >> 4) & 3
        if w == 0: continue
        print(f"  {w} x {h}  aspect={ar} refreshbin={rb}")
