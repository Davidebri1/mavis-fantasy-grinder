
import os, sys
from PIL import Image
RAW = sys.argv[1]; OUT = sys.argv[2]
os.makedirs(OUT, exist_ok=True)
for f in ["hoh_2K_1440x2560.png","menorca_2K_1440x2560.png","milford_2K_1440x2560.png"]:
    p = os.path.join(RAW,f)
    im = Image.open(p).convert("RGB")
    w = 640
    h = int(round(im.height*w/im.width))
    im2 = im.resize((w,h), Image.LANCZOS)
    o = os.path.join(OUT, "still_" + os.path.splitext(f)[0] + ".jpg")
    im2.save(o, "JPEG", quality=92)
    # centre crop at full res for texture/blemish detail
    cx, cy = im.width//2, im.height//2
    crop = im.crop((cx-360, cy-360, cx+360, cy+360)).resize((720,720), Image.LANCZOS)
    o2 = os.path.join(OUT, "crop_" + os.path.splitext(f)[0] + ".jpg")
    crop.save(o2, "JPEG", quality=92)
    print("OK", o, o2, im.size)
