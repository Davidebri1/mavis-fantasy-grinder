from PIL import Image
im = Image.open(r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate\raw\milford_2K_1440x2560.png").convert("RGB")
regions = [(560,940,700,1080), (540,410,680,550), (1090,1020,1230,1160)]
tiles = [im.crop(reg).resize((360,360), Image.LANCZOS) for reg in regions]
sheet = Image.new("RGB",(1100,360),(14,14,16))
for i,t in enumerate(tiles): sheet.paste(t,(i*370,0))
sheet.save(r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate\shots\milford_regions.png")
print("regions sheet written")
