
import hashlib, json, os, glob
dl = r"C:\Users\D\Downloads"
rows = []
for p in os.listdir(dl):
    ext = os.path.splitext(p)[1].lower()
    if ext not in ('.mp4','.mov','.webm','.png','.jpg','.jpeg','.webp'): continue
    fp = os.path.join(dl, p)
    if not os.path.isfile(fp): continue
    if not any(k in p.lower() for k in ('moewalls','live_loop','_2k_','gemini_generated','i2v_','gie','hbomax')): continue
    h = hashlib.sha256(open(fp,'rb').read()).hexdigest()[:16]
    rows.append({'name': p, 'size': os.path.getsize(fp), 'sha': h, 'ext': ext, 'mtime': os.path.getmtime(fp)})
rows.sort(key=lambda r: r['name'])
by = {}
for r in rows: by.setdefault(r['sha'], []).append(r['name'])
print('files', len(rows), 'unique', len(by))
for r in rows: print(r['name'], '|', round(r['size']/1048576,1), 'MB |', r['sha'])
print('--- exact dupe groups ---')
for h,v in by.items():
    if len(v)>1: print(h, v)
json.dump(rows, open(r"C:\Users\D\mavis-outlier\mavis-flow-library\batch-raw.json",'w'), indent=1)
